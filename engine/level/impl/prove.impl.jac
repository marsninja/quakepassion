impl Search.give(area: int, held: int) -> int {
    got = self.gives[area];
    for round_index in range(2) {
        for pair in self.gives_if[area] {
            if pair[1] & (held | got) == pair[1] {
                got |= pair[0];
            }
        }
    }
    return got;
}

impl Search.out_with(area: int, held: int) -> bool {
    return area in self.exits
        and (self.exit_bit == 0 or held & self.exit_bit != 0)
        and held & self.exit_wants[area] == self.exit_wants[area];
}

impl search_of(atlas: LevelGraph, leave_out: list[str] = []) -> Search {
    view = Search();
    places = graph_places(atlas);
    count = max([place.area for place in places] + [0]) + 1;
    view.count = count;
    tokens = graph_tokens(atlas);
    view.tokens = tokens;
    view.gives = [0 for _ in range(count)];
    view.deadly = [False for _ in range(count)];
    view.live = [False for _ in range(count)];
    needs = [0 for _ in range(count)];
    lifts: dict[int, int] = {};
    view.gives_if = [[] for _ in range(count)];
    for opener in graph_openers(atlas) {
        if opener.token in leave_out {
            continue;
        }
        bit = 1 << tokens.index(opener.token);
        prior = 0;
        for need in opener.needs {
            if need in tokens {
                prior |= 1 << tokens.index(need);
            }
        }
        for place in opener_places(opener) {
            if prior {
                view.gives_if[place.area].append([bit, prior]);
            } else {
                view.gives[place.area] |= bit;
            }
        }
    }
    for gate in graph_gates(atlas) {
        mask = 0;
        for need in gate.needs {
            mask |= 1 << tokens.index(need);
        }
        lifts[gate.model] = mask;
        for place in barred_places(gate) {
            needs[place.area] |= mask;
        }
    }
    view.exit_bit = (1 << tokens.index("exit")) if "exit" in tokens else 0;
    view.exit_wants = [0 for _ in range(count)];
    view.sure = [[] for _ in range(count)];
    view.maybe = [[] for _ in range(count)];
    view.ways = [[] for _ in range(count)];
    for place in places {
        view.live[place.area] = True;
        view.deadly[place.area] = place.deadly;
        if place.start {
            view.starts.append(place.area);
        }
        if place.way_out {
            view.exits.append(place.area);
            for need in place.exit_needs {
                if need in tokens {
                    view.exit_wants[place.area] |= 1 << tokens.index(need);
                }
            }
        }
        for move in [edge place ->:Move:->] {
            if move.to <= 0 or move.to >= count {
                continue;
            }
            wanted = (lifts.get(move.model, 0) if move.kind == TRAVEL_ELEVATOR else 0)
                | needs[move.to]
                | lifts.get(move.gate, 0);
            view.maybe[place.area].append([move.to, wanted]);
            view.ways[place.area].append(move);
            if move.must {
                view.sure[place.area].append([move.to, wanted]);
            }
        }
    }
    if atlas.arena {
        view.exits = list(view.starts);
    }
    return view;
}

impl bits_of(mask: int) -> int {
    count = 0;
    while mask > 0 {
        count += mask & 1;
        mask = mask >> 1;
    }
    return count;
}

impl prove(atlas: LevelGraph, leave_out: list[str] = []) -> Proof {
    proof = Proof();
    view = search_of(atlas, leave_out);
    proof.tokens = view.tokens;
    if not view.starts {
        proof.notes.append("no start");
        return proof;
    }
    if not view.exits {
        proof.notes.append("no way out");
        return proof;
    }
    span = 1 << len(view.tokens);
    start = view.starts[0];
    first = start * span + view.give(start, 0);
    seen = reach_states(view, first, span);
    proof.states = len(seen);
    good = good_states(view, seen, span);
    proof.finishes = first in good;
    for state in seen.keys() {
        area = state // span;
        if state in good or view.deadly[area] {
            continue;
        }
        proof.softlocks += 1;
        if len(proof.traps) < 8 {
            held = state % span;
            proof.traps.append(
                str(area)
                    + " holding ["
                    + ", ".join([
                        view.tokens[index]
                        for index in range(len(view.tokens))
                        if held & (1 << index)
                    ])
                    + "]",
            );
        }
    }
    if proof.finishes {
        sure_route(view, first, span, proof);
    }
    return proof;
}

impl reach_states(view: Search, first: int, span: int) -> dict[int, bool] {
    seen: dict[int, bool] = {first: True};
    todo = [first];
    while todo {
        state = todo.pop();
        area = state // span;
        held = state % span;
        for step in view.maybe[area] {
            if step[1] & held != step[1] {
                continue;
            }
            after = step[0] * span + (held | view.give(step[0], held));
            if after not in seen {
                seen[after] = True;
                todo.append(after);
            }
        }
    }
    return seen;
}

impl good_states(view: Search, seen: dict[int, bool], span: int) -> dict[int, bool] {
    masks: list[int] = [];
    for state in seen.keys() {
        held = state % span;
        if held in masks {
            continue;
        }
        at = len(masks);
        while at > 0 and bits_of(masks[at - 1]) < bits_of(held) {
            at -= 1;
        }
        masks.insert(at, held);
    }
    good: dict[int, bool] = {};
    for held in masks {
        frontier: list[int] = [];
        for area in range(view.count) {
            if not view.live[area] {
                continue;
            }
            if view.out_with(area, held) {
                frontier.append(area);
                continue;
            }
            for step in view.sure[area] {
                gained = held | view.give(step[0], held);
                if step[1] & held == step[1]
                    and gained != held
                    and (step[0] * span + gained) in good
                {
                    frontier.append(area);
                    break;
                }
            }
        }
        reached: dict[int, bool] = {};
        for area in frontier {
            reached[area] = True;
        }
        backward: list[list[int]] = [[] for _ in range(view.count)];
        for area in range(view.count) {
            for step in view.sure[area] {
                if step[1] & held == step[1] and view.give(step[0], held) | held == held {
                    backward[step[0]].append(area);
                }
            }
        }
        while frontier {
            area = frontier.pop();
            for before in backward[area] {
                if before not in reached {
                    reached[before] = True;
                    frontier.append(before);
                }
            }
        }
        for area in reached.keys() {
            good[area * span + held] = True;
        }
    }
    return good;
}

impl sure_route(view: Search, first: int, span: int, proof: Proof) {
    came: dict[int, int] = {first: -1};
    todo = [first];
    at = 0;
    goal = -1;
    while at < len(todo) {
        state = todo[at];
        at += 1;
        area = state // span;
        mask = state % span;
        if view.out_with(area, mask) {
            goal = state;
            break;
        }
        for step in view.sure[area] {
            if step[1] & mask != step[1] {
                continue;
            }
            after = step[0] * span + (mask | view.give(step[0], mask));
            if after not in came {
                came[after] = state;
                todo.append(after);
            }
        }
    }
    while goal >= 0 {
        proof.route.insert(0, goal // span);
        proof.holdings.insert(0, goal % span);
        goal = came[goal];
    }
}

impl explain_proof(atlas: LevelGraph, proof: Proof) -> list[str] {
    lines: list[str] = [];
    by_area: dict[int, Place] = {};
    for place in graph_places(atlas) {
        by_area[place.area] = place;
    }
    if proof.traps {
        view = search_of(atlas);
        span = 1 << len(view.tokens);
        words = proof.traps[0].split(" ");
        trap_area = int(words[0]);
        held = 0;
        inner = proof.traps[0][proof.traps[0].index("[") + 1:proof.traps[0].index("]")];
        for name in inner.split(", ") {
            if name in view.tokens {
                held |= 1 << view.tokens.index(name);
            }
        }
        closure: dict[int, bool] = {trap_area * span + held: True};
        todo = [trap_area * span + held];
        while todo {
            state = todo.pop();
            area = state // span;
            have = state % span;
            for step in view.sure[area] {
                if step[1] & have == step[1] {
                    after = step[0] * span + (have | view.give(step[0], have));
                    if after not in closure {
                        closure[after] = True;
                        todo.append(after);
                    }
                }
            }
        }
        inside = set([state // span for state in closure.keys()]);
        lines.append("first trap reaches " + str(len(inside)) + " places for sure");
        entered = 0;
        for place in graph_places(atlas) {
            if place.area in inside {
                continue;
            }
            for move in [edge place ->:Move:->] {
                if move.to in inside and entered < 4 {
                    entered += 1;
                    lines.append(
                        "  entered by "
                            + str(place.area)
                            + " -> "
                            + str(move.to)
                            + " kind "
                            + str(move.kind)
                            + (" sure" if move.must else " possible")
                            + " at "
                            + str(int(move.start.x))
                            + ","
                            + str(int(move.start.y))
                            + ","
                            + str(int(move.start.z))
                            + " to "
                            + str(int(move.finish.x))
                            + ","
                            + str(int(move.finish.y))
                            + ","
                            + str(int(move.finish.z)),
                    );
                }
            }
        }
        shown = 0;
        for area in inside {
            place = by_area.get(area, None);
            if place is None {
                continue;
            }
            for move in [edge place ->:Move:->] {
                if move.to not in inside and shown < 5 {
                    shown += 1;
                    barring = "";
                    target = by_area.get(move.to, None);
                    if target is not None {
                        for gate in [target <-:Bars:<-][?:Gate] {
                            barring += " barred by "
                                + gate.kind
                                + " "
                                + str(gate.model)
                                + " wanting "
                                + ",".join(gate.needs)
                                + " moving "
                                + str(int(gate.motion.x))
                                + ","
                                + str(int(gate.motion.y))
                                + ","
                                + str(int(gate.motion.z))
                                + " box z "
                                + str(int(gate.box.mins.z))
                                + ".."
                                + str(int(gate.box.maxs.z));
                        }
                    }
                    lines.append(
                        "  left by "
                            + str(area)
                            + " -> "
                            + str(move.to)
                            + " kind "
                            + str(move.kind)
                            + (" sure" if move.must else " possible")
                            + " at "
                            + str(int(move.start.x))
                            + ","
                            + str(int(move.start.y))
                            + ","
                            + str(int(move.start.z))
                            + " to "
                            + str(int(move.finish.x))
                            + ","
                            + str(int(move.finish.y))
                            + ","
                            + str(int(move.finish.z))
                            + barring,
                    );
                }
            }
        }
    }
    for trap in proof.traps[:3] {
        area = int(trap.split(" ")[0]);
        place = by_area.get(area, None);
        if place is None {
            continue;
        }
        lines.append(
            "trap at "
                + str(int(place.center.x))
                + ","
                + str(int(place.center.y))
                + ","
                + str(int(place.floor))
                + " liquid "
                + str(place.liquid)
                + " "
                + trap
                + " moves "
                + " ".join([
                    str(move.to) + ":" + str(move.kind) + ("" if move.must else "?")
                    for move in [edge place ->:Move:->]
                ]),
        );
    }
    if not proof.finishes {
        view = search_of(atlas);
        if view.starts {
            span = 1 << len(view.tokens);
            start = view.starts[0];
            seen = reach_states(view, start * span + view.give(start, 0), span);
            areas = set([state // span for state in seen.keys()]);
            lines.append(
                "from the start "
                    + str(len(areas))
                    + " of "
                    + str(len(by_area))
                    + " places reached; ways out at "
                    + str(view.exits[:4]),
            );
            sure_seen: dict[int, bool] = {start * span + view.give(start, 0): True};
            todo = [start * span + view.give(start, 0)];
            while todo {
                state = todo.pop();
                area = state // span;
                held = state % span;
                for step in view.sure[area] {
                    if step[1] & held == step[1] {
                        after = step[0] * span + (held | view.give(step[0], held));
                        if after not in sure_seen {
                            sure_seen[after] = True;
                            todo.append(after);
                        }
                    }
                }
            }
            sure_areas = set([state // span for state in sure_seen.keys()]);
            leaving = 0;
            for area in sure_areas {
                place = by_area.get(area, None);
                if place is None {
                    continue;
                }
                for move in [edge place ->:Move:->] {
                    if move.to not in sure_areas and leaving < 6 {
                        leaving += 1;
                        lines.append(
                            "sure region ("
                                + str(len(sure_areas))
                                + " places) left only by "
                                + str(area)
                                + " -> "
                                + str(move.to)
                                + " kind "
                                + str(move.kind)
                                + (" sure" if move.must else " possible")
                                + " from "
                                + str(int(move.start.x))
                                + ","
                                + str(int(move.start.y))
                                + ","
                                + str(int(move.start.z))
                                + " to "
                                + str(int(move.finish.x))
                                + ","
                                + str(int(move.finish.y))
                                + ","
                                + str(int(move.finish.z)),
                        );
                    }
                }
            }
            wanted: list[str] = [];
            for state in seen.keys() {
                area = state // span;
                held = state % span;
                for step in view.maybe[area] {
                    if step[1] & held != step[1] {
                        for index in range(len(view.tokens)) {
                            if step[1] & ~held & (1 << index) and view.tokens[index] not in wanted {
                                wanted.append(view.tokens[index]);
                            }
                        }
                    }
                }
            }
            for token in wanted[:6] {
                where: list[str] = [];
                for opener in graph_openers(atlas) {
                    if opener.token == token {
                        done = [place.area for place in opener_places(opener)];
                        where.append(
                            opener.kind
                                + " at "
                                + str(int(opener.point.x))
                                + ","
                                + str(int(opener.point.y))
                                + ","
                                + str(int(opener.point.z))
                                + " from "
                                + str(done[:4])
                                + " reached "
                                + str(len([area for area in done if area in areas])),
                        );
                    }
                }
                lines.append(
                    "wanted " + token + ": " + ("; ".join(where) if where else "nothing gives it")
                );
            }
        }
    }
    return lines;
}

impl prove_level(atlas: LevelGraph, required: bool = True) -> Proof {
    proof = prove(atlas);
    if proof.finishes and required {
        for token in proof.tokens {
            if not prove(atlas, [token]).finishes {
                proof.required.append(token);
            }
        }
    }
    mark_stages(atlas);
    return proof;
}

impl mark_stages(atlas: LevelGraph) {
    view = search_of(atlas);
    if not view.starts {
        return;
    }
    span = 1 << len(view.tokens);
    start = view.starts[0];
    seen = reach_states(view, start * span + view.give(start, 0), span);
    best: dict[int, int] = {};
    for state in seen.keys() {
        area = state // span;
        held = state % span;
        if area not in best or bits_of(held) < bits_of(best[area]) {
            best[area] = held;
        }
    }
    for place in graph_places(atlas) {
        place.stage = best.get(place.area, -1);
    }
}

impl prune_traps(atlas: LevelGraph, rounds: int = 4) -> int {
    removed = 0;
    for round_index in range(rounds) {
        proof = prove(atlas);
        if not proof.finishes or proof.softlocks == 0 {
            break;
        }
        view = search_of(atlas);
        span = 1 << len(view.tokens);
        start = view.starts[0];
        first = start * span + view.give(start, 0);
        seen = reach_states(view, first, span);
        good = good_states(view, seen, span);
        alive: dict[int, bool] = {};
        reached: dict[int, bool] = {};
        for state in seen.keys() {
            area = state // span;
            reached[area] = True;
            if state in good {
                alive[area] = True;
            }
        }
        dead: dict[int, bool] = {};
        for area in reached.keys() {
            if area in alive
                or view.deadly[area]
                or view.gives[area] != 0
                or view.gives_if[area]
                or area in view.starts
                or area in view.exits
            {
                continue;
            }
            dead[area] = True;
        }
        if not dead {
            break;
        }
        for place in graph_places(atlas) {
            if place.area in dead {
                atlas del ->:Holds:-> place;
                continue;
            }
            for target in [place ->:Move:->][?:Place] {
                if target.area in dead {
                    place del ->:Move:-> target;
                }
            }
        }
        removed += len(dead);
    }
    if removed {
        atlas.notes.append("pruned " + str(removed) + " places no one gets out of");
    }
    return removed;
}
