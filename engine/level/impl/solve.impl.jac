impl Plan.steps -> list[Step] {
    found: list[Step] = [];
    step = [self ->:First:->][?:Step];
    while step {
        found.append(step[0]);
        step = [step[0] ->:Then:->][?:Step];
    }
    return found;
}

impl Bans.move_banned(area: int, move: Move) -> bool {
    return self.moves.get(str(area) + ":" + str(move.to) + ":" + str(move.kind), -1.0) > self.now;
}

impl Bans.take_banned(area: int, token: str) -> bool {
    return self.takes.get(str(area) + ":" + token, -1.0) > self.now;
}

impl Bans.ban_move(step: MoveStep, until: float = 1.0e18) {
    self.moves[str(step.area) + ":" + str(step.to) + ":" + str(step.kind)] = until;
}

impl Bans.ban_take(step: DoStep, until: float = 1.0e18) {
    self.takes[str(step.area) + ":" + step.token] = until;
}

impl Solver.prepare {
    if self.view is not None {
        return;
    }
    view = search_of(self.atlas);
    self.view = view;
    self.span = 1 << len(view.tokens);
    for place in graph_places(self.atlas) {
        self.by_area[place.area] = place;
    }
}

impl Solver.gives(area: int, held: int, bans: Bans) -> int {
    view = self.view;
    if view is None {
        return 0;
    }
    mask = view.give(area, held);
    if bans.takes {
        for index in range(len(view.tokens)) {
            if mask & (1 << index) and bans.take_banned(area, view.tokens[index]) {
                mask &= ~(1 << index);
            }
        }
    }
    return mask;
}

impl Solver.solve(
    area: int, held: int, origin: Vec3, bans: Bans = Bans(), passed_over: set[int] = set()
) -> Plan {
    job = self.begin(area, held, origin, bans, passed_over);
    job.run();
    return job.plan;
}

impl Solver.begin(
    area: int, held: int, origin: Vec3, bans: Bans = Bans(), passed_over: set[int] = set()
) -> SolveJob {
    self.prepare();
    plan = Plan(area=area, held=held);
    job = SolveJob(solver=self, plan=plan, origin=origin, bans=bans, passed_over=passed_over);
    view = self.view;
    if view is None or area <= 0 or area >= view.count or not view.live[area] {
        plan.reason = "standing in no place of the graph";
        job.finished = True;
        return job;
    }
    if not view.exits {
        plan.reason = "the graph has no way out";
        job.finished = True;
        return job;
    }
    job.begun = held | self.gives(area, held, bans);
    first = area * self.span + job.begun;
    job.cost[first] = 0.0;
    job.heap.append([0.0, float(first)]);
    return job;
}

impl Solver.takes(gained: int, area: int, near: Vec3) -> list[DoStep] {
    view = self.view;
    found: list[DoStep] = [];
    if view is None or gained == 0 {
        return found;
    }
    for index in range(len(view.tokens)) {
        if gained & (1 << index) == 0 {
            continue;
        }
        best: Opener | None = None;
        nearest = 1.0e18;
        for opener in graph_openers(self.atlas) {
            if opener.token != view.tokens[index]
                or area not in [place.area for place in opener_places(opener)]
            {
                continue;
            }
            distance = opener.point.sub(near).length();
            if distance < nearest {
                nearest = distance;
                best = opener;
            }
        }
        if best is not None {
            found.append(
                DoStep(
                    area=area, kind=best.kind, token=best.token, point=best.point, what=best.what
                ),
            );
        }
    }
    return found;
}

impl Solver.token_bit(token: str) -> int {
    self.prepare();
    view = self.view;
    if view is None or token not in view.tokens {
        return 0;
    }
    return 1 << view.tokens.index(token);
}

impl Solver.held_words(held: int) -> str {
    view = self.view;
    if view is None {
        return "";
    }
    return ", ".join([
        view.tokens[index]
        for index in range(len(view.tokens))
        if held & (1 << index)
    ]);
}

impl SolveJob.run(states: int = 0) -> bool {
    if self.finished {
        return True;
    }
    solver = self.solver;
    view = solver.view;
    if view is None {
        self.finished = True;
        return True;
    }
    span = solver.span;
    bans = self.bans;
    passed_over = self.passed_over;
    begun = self.begun;
    cost = self.cost;
    came = self.came;
    came_by = self.came_by;
    heap = self.heap;
    done = self.done;
    looked = 0;
    while heap and self.popped < SOLVE_SEARCH {
        if states > 0 and looked >= states {
            return False;
        }
        looked += 1;
        top = solve_heap_pop(heap);
        state = int(top[1]);
        if state in done {
            continue;
        }
        done[state] = True;
        self.popped += 1;
        at = state // span;
        mask = state % span;
        if at not in passed_over and view.out_with(at, mask) {
            self.goal = state;
            break;
        }
        if mask != begun and self.nearest_gain < 0 {
            self.nearest_gain = state;
        }
        from_place = solver.by_area.get(at, None);
        steps = view.maybe[at];
        for index in range(len(steps)) {
            step = steps[index];
            if step[1] & mask != step[1] {
                continue;
            }
            move = view.ways[at][index];
            if (move.fall and not solver.falls) or (bans.moves and bans.move_banned(at, move)) {
                continue;
            }
            to_place = solver.by_area.get(step[0], None);
            length = 16.0;
            if from_place is not None and to_place is not None {
                length = max(16.0, to_place.center.sub(from_place.center).length());
            }
            length = length if move.must else length * SOLVE_MAYBE_SCALE;
            if view.deadly[step[0]] {
                length += SOLVE_DEADLY_COST;
            }
            after_mask = mask | solver.gives(step[0], mask, bans);
            after = step[0] * span + after_mask;
            total = top[0] + length + (SOLVE_TOKEN_COST if after_mask != mask else 0.0);
            if after not in done and total < cost.get(after, 1.0e18) {
                cost[after] = total;
                came[after] = state;
                came_by[after] = index;
                solve_heap_push(heap, [total, float(after)]);
            }
        }
    }
    self.finished = True;
    self.lay_out();
    return True;
}

impl SolveJob.lay_out {
    solver = self.solver;
    view = solver.view;
    if view is None {
        return;
    }
    plan = self.plan;
    area = plan.area;
    held = plan.held;
    bans = self.bans;
    came = self.came;
    came_by = self.came_by;
    span = solver.span;
    goal = self.goal;
    plan.to_exit = goal >= 0;
    if goal < 0 {
        goal = self.nearest_gain;
    }
    if goal < 0 {
        plan.reason = "no way out from place "
            + str(area)
            + " holding ["
            + solver.held_words(held)
            + "]";
        return;
    }
    states = [goal];
    while states[0] in came {
        states.insert(0, came[states[0]]);
    }
    wanted = (view.exit_bit | view.exit_wants[goal // span]) if plan.to_exit else 0;
    for at in range(1, len(states)) {
        wanted |= view.maybe[states[at - 1] // span][came_by[states[at]]][1];
    }
    if not plan.to_exit {
        wanted |= (goal % span) & ~held;
    }
    last: Step | None = None;
    last_point = self.origin;
    gained = solver.gives(area, held, bans) & ~held & wanted;
    for step in solver.takes(gained, area, last_point) {
        last = solve_link(plan, last, step);
        last_point = step.point;
    }
    for at in range(1, len(states)) {
        from_area = states[at - 1] // span;
        move = view.ways[from_area][came_by[states[at]]];
        last = solve_link(
            plan,
            last,
            MoveStep(
                area=from_area,
                to=move.to,
                kind=move.kind,
                model=move.model,
                start=move.start,
                finish=move.finish,
                time=move.time,
                must=move.must,
            ),
        );
        last_point = move.finish;
        gained = (states[at] % span) & ~(states[at - 1] % span) & wanted;
        for step in solver.takes(gained, move.to, last_point) {
            last = solve_link(plan, last, step);
            last_point = step.point;
        }
    }
    plan.found = True;
}

impl solve_link(plan: Plan, last: Step | None, step: Step) -> Step {
    if last is None {
        plan +>:First:+> step;
    } else {
        last +>:Then:+> step;
    }
    return step;
}

impl solve_heap_push(heap: list[list[float]], item: list[float]) {
    heap.append(item);
    at = len(heap) - 1;
    while at > 0 {
        parent = (at - 1) // 2;
        if heap[parent][0] <= heap[at][0] {
            break;
        }
        swap = heap[parent];
        heap[parent] = heap[at];
        heap[at] = swap;
        at = parent;
    }
}

impl solve_heap_pop(heap: list[list[float]]) -> list[float] {
    top = heap[0];
    last = heap.pop();
    if heap {
        heap[0] = last;
        at = 0;
        while True {
            left = at * 2 + 1;
            right = left + 1;
            least = at;
            if left < len(heap) and heap[left][0] < heap[least][0] {
                least = left;
            }
            if right < len(heap) and heap[right][0] < heap[least][0] {
                least = right;
            }
            if least == at {
                break;
            }
            swap = heap[least];
            heap[least] = heap[at];
            heap[at] = swap;
            at = least;
        }
    }
    return top;
}
