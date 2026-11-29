impl line_distance_squared(point: Vec3, a: Vec3, b: Vec3) -> float {
    along = b.sub(a);
    span = along.dot(along);
    t = point.sub(a).dot(along) / span if span > 0.000001 else 0.0;
    nearest = a.add(along.scale(max(0.0, min(1.0, t))));
    gap = point.sub(nearest);
    return gap.dot(gap);
}

impl avoid_spot_type(origin: Vec3, passage: Passage, spots: list[AvoidSpot]) -> int {
    between = passage.kind not in [
        TRAVEL_WALKOFFLEDGE,
        TRAVEL_JUMP,
        TRAVEL_TELEPORT,
        TRAVEL_ELEVATOR,
        TRAVEL_ROCKETJUMP,
        TRAVEL_BFGJUMP,
        TRAVEL_JUMPPAD,
        TRAVEL_FUNCBOB,
    ];
    kind = 0;
    for spot in spots {
        reach = spot.radius * spot.radius;
        near = line_distance_squared(spot.origin, origin, passage.start);
        from_start = spot.origin.sub(passage.start);
        from_origin = spot.origin.sub(origin);
        if near < reach and from_origin.dot(from_origin) > near {
            kind = spot.kind;
        } elif between {
            along = line_distance_squared(spot.origin, passage.start, passage.finish);
            if along < reach and from_start.dot(from_start) > along {
                kind = spot.kind;
            }
        } elif near < reach and from_start.dot(from_start) > near {
            kind = spot.kind;
        }
        if kind == AVOID_ALWAYS {
            return kind;
        }
    }
    return kind;
}

impl AvoidReach.add(passage: Passage, now: float) {
    if self.passage is passage {
        self.tries = self.tries + 1 if self.until > now else 1;
        self.until = now + AVOIDREACH_TIME;
    } elif self.until < now {
        self.passage = passage;
        self.until = now + AVOIDREACH_TIME;
        self.tries = 1;
    }
}

impl AvoidReach.avoids(passage: Passage, now: float) -> bool {
    return self.passage is passage and self.until >= now and self.tries > AVOIDREACH_TRIES;
}

impl AvoidReach.reset {
    self.passage = None;
    self.until = 0.0;
    self.tries = 0;
}

impl AvoidReach.reset_last {
    if self.until > 0.0 {
        self.until = 0.0;
        if self.tries > 0 {
            self.tries -= 1;
        }
    }
}

impl NavMesh.enable_area(area: int, enable: bool) -> bool {
    was_open = area not in self.disabled;
    if area <= 0 or area >= len(self.areas) or was_open == enable {
        return was_open;
    }
    if enable {
        self.disabled.discard(area);
    } else {
        self.disabled.add(area);
    }
    closed = sorted([shut for shut in self.disabled if self.aas.areas[shut].reach_count > 0]);
    if closed not in self.closures {
        self.closures.append(closed);
    }
    self.closure = self.closures.index(closed);
    return was_open;
}

impl NavMesh.allows(passage: Passage, flags: int) -> bool {
    return passage.flags & ~flags == 0 and passage.target not in self.disabled;
}

impl NavMesh.table_key(goal: int, flags: int, open_doors: bool = False) -> int {
    profile = flags * 64 + (0 if open_doors else self.closure);
    if profile not in self.profiles {
        if len(self.profiles) >= 64 {
            self.profiles = [];
            self.tables = {};
            self.recent = [];
            self.jobs = [];
        }
        self.profiles.append(profile);
    }
    return goal * 64 + self.profiles.index(profile);
}

impl NavMesh.times_to(goal: int, flags: int = TFL_DEFAULT) -> list[int] {
    key = self.table_key(goal, flags);
    if key in self.tables {
        return self.tables[key];
    }
    job = self.job_for(goal, flags);
    while job.frontier {
        self.relax(job, UNREACHED);
    }
    return self.finish(job);
}

impl NavMesh.times_ready(goal: int, flags: int = TFL_DEFAULT) -> list[int] | None {
    key = self.table_key(goal, flags);
    if key in self.tables {
        return self.tables[key];
    }
    self.job_for(goal, flags);
    return None;
}

impl NavMesh.times_for(goal: int, flags: int = TFL_DEFAULT) -> list[int] | None {
    ready = self.times_ready(goal, flags);
    if ready is None and flags != TFL_DEFAULT {
        key = self.table_key(goal, TFL_DEFAULT);
        if key in self.tables {
            return self.tables[key];
        }
    }
    return ready;
}

impl NavMesh.times_about(goal: int, flags: int = TFL_DEFAULT) -> list[int] | None {
    ready = self.times_for(goal, flags);
    if ready is None and self.closure != 0 {
        for choice in [flags, TFL_DEFAULT] {
            key = self.table_key(goal, choice, True);
            if key in self.tables {
                return self.tables[key];
            }
        }
    }
    return ready;
}

impl NavMesh.advance_tables(budget: int = TABLE_BUDGET) {
    spent = 0;
    while self.jobs and spent < budget {
        job = self.jobs[0];
        spent += self.relax(job, budget - spent);
        if not job.frontier {
            self.finish(job);
        }
    }
}

impl NavMesh.job_for(goal: int, flags: int = TFL_DEFAULT) -> TravelJob {
    key = self.table_key(goal, flags);
    for queued in self.jobs {
        if queued.key == key {
            return queued;
        }
    }
    times = [UNREACHED for area in self.areas];
    times[goal] = 0;
    job = TravelJob(
        goal=goal,
        times=times,
        flags=flags,
        closed=set(self.disabled),
        key=key,
        frontier=[self.areas[goal]],
    );
    self.jobs.append(job);
    return job;
}

impl NavMesh.relax(job: TravelJob, budget: int) -> int {
    count = min(len(job.frontier), max(1, budget // 2));
    chunk = job.frontier[0:count];
    job.frontier = job.frontier[count:];
    for area in chunk {
        job.queued.discard(area.index);
    }
    relax = self spawn TravelTimes(
        times=job.times,
        areas=self.areas,
        chunk=chunk,
        queued=job.queued,
        allowed=job.flags,
        closed=job.closed,
    );
    job.frontier.extend(relax.reached);
    return relax.relaxed;
}

impl NavMesh.finish(job: TravelJob) -> list[int] {
    if job in self.jobs {
        self.jobs.remove(job);
    }
    self.tables[job.key] = job.times;
    self.recent.append(job.key);
    if len(self.recent) > 512 {
        oldest = self.recent.pop(0);
        if oldest in self.tables {
            self.tables.pop(oldest);
        }
    }
    return job.times;
}

impl NavMesh.locate(origin: Vec3) -> int {
    fallback = 0;
    drops = [0.0, -0.25, -10.0, -24.0];
    for step in range(1, 65) {
        drops.append(float(step) * 16.0);
    }
    for drop in drops {
        area = self.aas.area_at(origin.sub(Vec3(z=drop)));
        if area <= 0 or self.aas.areas[area].flags & AREA_DISABLED != 0 {
            continue;
        }
        if self.aas.areas[area].flags & AREA_GROUNDED != 0
            and self.aas.areas[area].reach_count > 0
        {
            return area;
        }
        if fallback == 0 {
            fallback = area;
        }
    }
    return fallback;
}

impl run_time(a: Vec3, b: Vec3) -> int {
    return int(a.sub(b).length() / 3.2);
}

impl TravelTimes.start with NavMesh entry {
    visit self.chunk;
}

impl TravelTimes.settle with NavArea entry {
    visit [here <-:Enters:<-];
}

impl TravelTimes.relax with Passage entry {
    self.relaxed += 1;
    if here.flags & ~self.allowed or here.target in self.closed {
        return;
    }
    candidate = self.times[here.target] + here.cost;
    if candidate < self.times[here.source] {
        self.times[here.source] = candidate;
        if here.source not in self.queued {
            self.queued.add(here.source);
            self.reached.append(self.areas[here.source]);
        }
    }
}

impl bob_ends(face: int, packed: int) -> tuple[int, float, float] {
    spawnflags = face >> 16;
    axis = 0 if spawnflags & 1 else (1 if spawnflags & 2 else 2);
    near = (packed >> 16) & 65535;
    far = packed & 65535;
    if near > 32767 {
        near -= 65536;
    }
    if far > 32767 {
        far -= 65536;
    }
    return (axis, float(near), float(far));
}

impl passage_mover(aas: Aas, reach: AasReach) -> int {
    through: list[tuple[int, Vec3]] = [];
    if reach.kind in [TRAVEL_BARRIERJUMP, TRAVEL_WATERJUMP] {
        through = aas.trace_areas(
            reach.start, Vec3(x=reach.start.x, y=reach.start.y, z=reach.finish.z), 32
        );
    } elif reach.kind == TRAVEL_WALKOFFLEDGE {
        through = aas.trace_areas(
            Vec3(x=reach.finish.x, y=reach.finish.y, z=reach.start.z), reach.finish, 32
        );
    }
    for crossed in through {
        model = area_mover_model(aas.areas[crossed[0]].contents);
        if model > 0 {
            return model;
        }
    }
    return area_mover_model(aas.areas[reach.area].contents);
}

impl build_navmesh(world: World, aas: Aas, bsp: Bsp | None = None) -> NavMesh {
    mesh = NavMesh(aas=aas);
    for i in range(len(aas.areas)) {
        mesh.areas.append(NavArea(index=i, center=aas.areas[i].center));
    }
    for i in range(len(aas.areas)) {
        area = aas.areas[i];
        if i == 0 or area.flags & AREA_DISABLED != 0 {
            continue;
        }
        for r in range(area.first_reach, area.first_reach + area.reach_count) {
            reach = aas.reaches[r];
            if reach.area == 0 or aas.areas[reach.area].flags & AREA_DISABLED != 0 {
                continue;
            }
            passage = Passage(
                kind=reach.kind,
                start=reach.start,
                finish=reach.finish,
                time=reach.time,
                source=i,
                target=reach.area,
                cost=run_time(area.center, reach.start)
                    + reach.time
                    + run_time(reach.finish, aas.areas[reach.area].center),
                flags=travel_flag_for_type(reach.kind)
                    | area_contents_travel_flags(aas.areas[reach.area].contents),
            );
            passage.mover = passage_mover(aas, reach);
            if reach.kind in [TRAVEL_ELEVATOR, TRAVEL_FUNCBOB] {
                passage.model = reach.face_num & 65535;
                if reach.kind == TRAVEL_FUNCBOB {
                    ends = bob_ends(reach.face_num, reach.edge_num);
                    passage.axis = ends[0];
                    passage.near = ends[1];
                    passage.far = ends[2];
                }
                if bsp is not None and passage.model < len(bsp.models) {
                    record = bsp.models[passage.model];
                    mesh.mover_bounds[passage.model] = AABB(mins=record.mins, maxs=record.maxs);
                }
            }
            mesh.areas[i] +>:Exits:+> passage;
            passage +>:Enters:+> mesh.areas[reach.area];
        }
    }
    world +>:HasNavMesh:+> mesh;
    return mesh;
}

impl jump_launch(start: Vec3, finish: Vec3) -> Vec3 {
    delta = finish.sub(start);
    discriminant = max(0.0, 270.0 * 270.0 - 1600.0 * delta.z);
    duration = (270.0 + math.sqrt(discriminant)) / 800.0;
    horizontal = Vec3(x=delta.x, y=delta.y).scale(1.0 / max(0.05, duration));
    if horizontal.length() > 320.0 {
        horizontal = horizontal.normalized().scale(320.0);
    }
    return horizontal.add(Vec3(z=270.0));
}

impl jump_run_start(mesh: NavMesh, area: int, passage: Passage) -> Vec3 | None {
    back = Vec3(x=passage.start.x - passage.finish.x, y=passage.start.y - passage.finish.y);
    if back.length() < 0.001 {
        return None;
    }
    back = back.normalized();
    room = 0.0;
    while room < 80.0 {
        probe = passage.start.add(back.scale(room + 10.0)).add(Vec3(z=2.0));
        if mesh.aas.area_at(probe) != area {
            break;
        }
        room += 10.0;
    }
    if room <= 0.0 {
        return None;
    }
    return passage.start.add(back.scale(room));
}

impl BotRoute.add(point: Vec3, area: int, launch: Vec3 = Vec3(), passage: Passage | None = None) {
    self.points.append(point);
    self.areas.append(area);
    self.launches.append(launch);
    self.passages.append(passage);
}

impl BotRoute.advance(clock: float) {
    self.points.pop(0);
    self.areas.pop(0);
    if self.launches {
        self.launches.pop(0);
    }
    if self.passages {
        self.passages.pop(0);
    }
    self.leg_started = clock;
    self.jumped = False;
    self.noted = False;
    self.gap = 0.0;
    self.gap_checked = -1000.0;
    self.begun = False;
}

impl BotRoute.abandon {
    self.points.clear();
    self.areas.clear();
    self.launches.clear();
    self.passages.clear();
    self.leg_started = -1.0;
}

impl best_exit(
    mesh: NavMesh,
    area: int,
    position: Vec3,
    times: list[int],
    flags: int,
    avoid: AvoidReach | None = None,
    now: float = 0.0,
    came_from: int = 0,
    spots: list[AvoidSpot] = [],
) -> Passage | None {
    best: Passage | None = None;
    best_cost = UNREACHED;
    for passage in [mesh.areas[area] ->:Exits:->][?:Passage] {
        if times[passage.target] >= UNREACHED or not mesh.allows(passage, flags) {
            continue;
        }
        if came_from > 0 and passage.target == came_from {
            continue;
        }
        if spots and avoid_spot_type(position, passage, spots) != 0 {
            continue;
        }
        if avoid is not None and avoid.avoids(passage, now) {
            continue;
        }
        cost = run_time(position, passage.start)
            + passage.time
            + run_time(passage.finish, mesh.areas[passage.target].center)
            + times[passage.target];
        if cost < best_cost {
            best_cost = cost;
            best = passage;
        }
    }
    return best;
}

impl predict_mover(
    mesh: NavMesh,
    area: int,
    origin: Vec3,
    goal_area: int,
    flags: int,
    max_areas: int = 100,
    max_time: int = 1000,
) -> int {
    if area == 0 or goal_area == 0 {
        return 0;
    }
    times = mesh.times_for(goal_area, flags);
    if times is None or times[area] >= UNREACHED {
        return 0;
    }
    position = origin;
    spent = 0;
    steps = 0;
    while area != goal_area and steps < max_areas {
        passage = best_exit(mesh, area, position, times, flags);
        if passage is None {
            return 0;
        }
        if passage.mover > 0 {
            return passage.mover;
        }
        spent += run_time(position, passage.start) + passage.time;
        if spent > max_time {
            return 0;
        }
        position = passage.finish;
        area = passage.target;
        steps += 1;
    }
    return 0;
}

impl plan_route(
    mesh: NavMesh,
    origin: Vec3,
    goal: Vec3,
    limit: int = 32,
    flags: int = TFL_DEFAULT,
    goal_area: int = 0,
    avoid: AvoidReach | None = None,
    now: float = 0.0,
    spots: list[AvoidSpot] = [],
) -> BotRoute {
    route = BotRoute();
    here_area = mesh.locate(origin);
    if goal_area == 0 {
        goal_area = mesh.locate(goal);
    }
    if here_area == 0 or goal_area == 0 {
        return route;
    }
    ready = mesh.times_for(goal_area, flags);
    if ready is None {
        route.pending = True;
        return route;
    }
    times: list[int] = ready;
    if times[here_area] >= UNREACHED {
        return route;
    }
    area = here_area;
    position = origin;
    steps = 0;
    came_from = 0;
    while area != goal_area and steps < limit {
        best = best_exit(
            mesh, area, position, times, flags, avoid if steps == 0 else None, now, came_from, spots
        );
        if best is None {
            return route;
        }
        came_from = area;
        if best.kind in [TRAVEL_TELEPORT, TRAVEL_JUMPPAD] {
            aim = best.start;
            if best.kind == TRAVEL_TELEPORT {
                into = Vec3(x=best.start.x - position.x, y=best.start.y - position.y);
                if into.length() > 1.0 {
                    aim = best.start.add(into.normalized().scale(16.0));
                }
            }
            route.add(aim, best.target, passage=best);
            route.found = True;
            return route;
        }
        if best.kind in [
            TRAVEL_ROCKETJUMP,
            TRAVEL_BFGJUMP,
            TRAVEL_LADDER,
            TRAVEL_WATERJUMP,
            TRAVEL_ELEVATOR,
            TRAVEL_FUNCBOB,
        ]
        {
            route.add(best.finish, best.target, passage=best);
        } else {
            if best.kind == TRAVEL_JUMP {
                run_up = jump_run_start(mesh, area, best);
                if run_up is not None {
                    route.add(run_up, 0, passage=best);
                }
            }
            if best.kind in [TRAVEL_BARRIERJUMP, TRAVEL_JUMP] {
                route.add(best.start, 0, jump_launch(best.start, best.finish), best);
            } elif best.kind == TRAVEL_WALKOFFLEDGE {
                route.add(best.start, 0, passage=best);
            }
            route.add(best.finish, best.target, passage=best);
        }
        position = best.finish;
        area = best.target;
        steps += 1;
    }
    if area == goal_area {
        route.add(goal, 0);
    }
    route.found = True;
    return route;
}

impl area_travel_time(
    mesh: NavMesh, area: int, origin: Vec3, goal_area: int, flags: int = TFL_DEFAULT
) -> int {
    if area == 0 {
        return 0;
    }
    return exits_travel_time(
        mesh, area, [mesh.areas[area] ->:Exits:->][?:Passage], origin, goal_area, flags
    );
}

impl exits_travel_time(
    mesh: NavMesh,
    area: int,
    exits: list[Passage],
    origin: Vec3,
    goal_area: int,
    flags: int = TFL_DEFAULT,
) -> int {
    if area == 0 or goal_area == 0 {
        return 0;
    }
    if area == goal_area {
        return 1;
    }
    times = mesh.times_about(goal_area, flags);
    if times is None or times[area] >= UNREACHED {
        return 0;
    }
    best = UNREACHED;
    for passage in exits {
        if times[passage.target] >= UNREACHED or not mesh.allows(passage, flags) {
            continue;
        }
        cost = run_time(origin, passage.start)
            + passage.time
            + run_time(passage.finish, mesh.areas[passage.target].center)
            + times[passage.target];
        best = min(best, cost);
    }
    return max(1, best if best < UNREACHED else times[area]);
}

impl reachable(mesh: NavMesh, origin: Vec3, goal: Vec3, flags: int = TFL_DEFAULT) -> bool {
    here_area = mesh.locate(origin);
    goal_area = mesh.locate(goal);
    if here_area == 0 or goal_area == 0 {
        return False;
    }
    if here_area == goal_area {
        return True;
    }
    times = mesh.times_for(goal_area, flags);
    return times is not None and times[here_area] < UNREACHED;
}
