impl run_body(
    collision: CollisionMap,
    profile: MovementProfile,
    origin: Vec3,
    direction: Vec3,
    takeoff: Vec3 | None,
    run_up: float,
    tick: float = 1.0 / 120.0,
) -> Vec3 | None {
    heading = Vec3(x=direction.x, y=direction.y).normalized();
    body = Player();
    begin = origin.sub(heading.scale(run_up));
    if collision.trace(begin, begin).start_solid {
        begin = origin;
    }
    body.pos = begin.add(Vec3(z=collision.eye_height));
    body.yaw = math.atan2(heading.y, heading.x);
    body.grounded = True;
    left = False;
    jumped = takeoff is None;
    for count in range(int(3.0 / tick)) {
        feet = body.pos.sub(Vec3(z=collision.eye_height));
        jump = False;
        if not jumped and takeoff is not None and feet.sub(takeoff).dot(heading) >= 0.0 {
            jump = True;
            jumped = True;
        }
        body spawn MovePlayer(
            collision=collision,
            wish=heading,
            jump=jump,
            command=Vec3(y=1.0),
            command_full=400.0,
            profile=profile,
            dt=tick,
        );
        if not body.grounded {
            left = True;
        }
        if left and body.grounded {
            return body.pos.sub(Vec3(z=collision.eye_height));
        }
        if feet.z < origin.z - 1024.0 {
            return None;
        }
    }
    return None;
}

impl profile_jump(profile: MovementProfile) -> float {
    return profile.jump_speed if profile.jump_speed > 0.0 else 270.0;
}

impl arc_landing(collision: CollisionMap, origin: Vec3, velocity: Vec3, gravity: float) -> Vec3
    | None {
    at = origin;
    moving = velocity;
    step = 0.05;
    for count in range(40) {
        next_at = at.add(moving.scale(step)).add(Vec3(z=-0.5 * gravity * step * step));
        moving = moving.add(Vec3(z=-gravity * step));
        swept = collision.trace(at, next_at);
        if swept.start_solid {
            return None;
        }
        if swept.fraction < 1.0 {
            if swept.normal.z >= 0.7 {
                return swept.end;
            }
            into = moving.dot(swept.normal);
            moving = moving.sub(swept.normal.scale(into));
            at = swept.end;
            continue;
        }
        at = next_at;
        if at.z < origin.z - 1024.0 {
            return None;
        }
    }
    return None;
}

impl walks_into(aas: Aas, into: int, target: int) -> bool {
    info = aas.areas[into];
    for r in range(info.first_reach, info.first_reach + info.reach_count) {
        reach = aas.reaches[r];
        if reach.area == target and reach.kind in [TRAVEL_WALK, TRAVEL_SWIM] {
            return True;
        }
    }
    return False;
}

impl read_level_graph(
    world: World, level: Level, build: NavBuild | None = None, options: ReadOptions | None = None
) -> LevelGraph {
    if options is None {
        options = ReadOptions();
    }
    began = time.time();
    if build is None {
        build = compile_navigation(world, level);
    }
    aas = build.aas;
    mesh = build_navmesh(world, aas, level.bsp);
    atlas = LevelGraph(name=level.name, game=level.bsp.game);
    atlas.notes.append(
        "navigation " + build.summary() + " in " + str(round(time.time() - began, 1)) + " s"
    );
    resting = set(build.rest_areas);
    places: list[Place] = [Place(area=0)];
    for index in range(1, len(aas.areas)) {
        info = aas.areas[index];
        contents = info.contents;
        place = Place(
            area=index,
            center=info.center,
            box=AABB(mins=info.mins, maxs=info.maxs),
            resting=index in resting,
            flags=info.flags,
            contents=contents,
        );
        place.floor = info.center.z - 24.0;
        place.deadly = contents & (AREACONTENTS_LAVA | AREACONTENTS_SLIME | AREACONTENTS_DONOTENTER)
            != 0;
        if contents & AREACONTENTS_MOVER != 0 {
            place.mover = contents >> AREACONTENTS_MODELNUMSHIFT;
        }
        places.append(place);
        atlas +>:Holds:+> place;
    }
    sound_places(level, places);
    collision = level.collision;
    profile = level.movement;
    began = time.time();
    jumps = 0;
    sure_jumps = 0;
    for index in range(1, len(aas.areas)) {
        info = aas.areas[index];
        for r in range(info.first_reach, info.first_reach + info.reach_count) {
            reach = aas.reaches[r];
            if reach.area <= 0 or reach.area >= len(places) {
                continue;
            }
            sure = True;
            if reach.kind == TRAVEL_JUMP and options.sims {
                jumps += 1;
                sure = False;
                for run_up in [96.0, 40.0, 16.0, 0.0] {
                    landed = run_body(
                        collision,
                        profile,
                        reach.start,
                        reach.finish.sub(reach.start),
                        reach.start,
                        run_up,
                    );
                    if landed is not None {
                        into = mesh.locate(landed);
                        sure = into == reach.area
                            or landed.sub(reach.finish).length() < 48.0
                            or (0 < into < len(aas.areas) and walks_into(aas, into, reach.area));
                    }
                    if sure {
                        break;
                    }
                }
                if sure {
                    sure_jumps += 1;
                }
            }
            places[index] +>:Move(
                kind=reach.kind,
                to=reach.area,
                must=sure,
                model=reach.face_num & 65535 if reach.kind == TRAVEL_ELEVATOR else 0,
                start=reach.start,
                finish=reach.finish,
                time=reach.time,
            ):+> places[reach.area];
        }
    }
    falls = 0;
    grid = build.grid;
    if grid is not None and options.sims {
        tried: dict[tuple[int, int], bool] = {};
        bit = 1;
        for (dx, dy) in [(1.0, 0.0), (-1.0, 0.0), (0.0, 1.0), (0.0, -1.0)] {
            for spot in grid.spots {
                if not spot.ledge
                    or spot.walks & bit != 0
                    or spot.area <= 0
                    or (spot.area, bit) in tried
                    or spot.liquid != 0
                {
                    continue;
                }
                tried[(spot.area, bit)] = True;
                way = Vec3(x=dx, y=dy);
                for leap in [0.0, profile_jump(profile)] {
                    landed = arc_landing(
                        collision,
                        spot.origin,
                        way.scale(320.0).add(Vec3(z=leap)),
                        level.movement.gravity if level.movement.gravity > 0.0 else 800.0,
                    );
                    if landed is None {
                        continue;
                    }
                    into = mesh.locate(landed);
                    if 0 < into < len(places) and landed.z > places[into].box.maxs.z + 16.0 {
                        into = place_at_height(places, landed);
                    }
                    if 0 < into < len(places) and into != spot.area {
                        places[spot.area] +>:Move(
                            kind=TRAVEL_WALKOFFLEDGE,
                            to=into,
                            must=False,
                            start=spot.origin,
                            finish=landed,
                            fall=True,
                        ):+> places[into];
                        falls += 1;
                    }
                }
            }
            bit *= 2;
        }
    }
    atlas.notes.append(
        "jumps sure "
            + str(sure_jumps)
            + "/"
            + str(jumps)
            + ", falls "
            + str(falls)
            + " in "
            + str(round(time.time() - began, 1))
            + " s",
    );
    read_gates(atlas, world, level, mesh, places);
    read_trains(atlas, world, level, mesh, places);
    share_openers(atlas, level);
    shot_through_gates(atlas, level);
    read_exits(atlas, world, level, mesh, places);
    read_things(atlas, world, level, mesh, places);
    hand_missing_keys(atlas, places);
    return atlas;
}

impl place_at_height(places: list[Place], point: Vec3) -> int {
    best = 0;
    nearest = 1.0e9;
    for place in places[1:] {
        if place.mover != 0 {
            continue;
        }
        box = place.box;
        if box.mins.z - 4.0 <= point.z <= box.maxs.z + 4.0
            and box.mins.x - 32.0 <= point.x <= box.maxs.x + 32.0
            and box.mins.y - 32.0 <= point.y <= box.maxs.y + 32.0
        {
            distance = Vec3(x=place.center.x - point.x, y=place.center.y - point.y).length();
            if distance < nearest {
                nearest = distance;
                best = place.area;
            }
        }
    }
    return best;
}

impl hand_missing_keys(atlas: LevelGraph, places: list[Place]) {
    given: list[str] = [opener.token for opener in [atlas ->:Offers:->][?:Opener]];
    starts = [place for place in places[1:] if place.start];
    if not starts {
        return;
    }
    for gate in [atlas ->:Guards:->][?:Gate] {
        for need in gate.needs {
            if need in given or not need.startswith("key") {
                continue;
            }
            given.append(need);
            opener = Opener(kind="pickup", token=need, point=starts[0].center, what=need);
            atlas +>:Offers:+> opener;
            opener +>:DoneFrom:+> starts[0];
            atlas.notes.append("key " + need + " is not in the level: handed over at the start");
        }
    }
}

impl sound_places(level: Level, places: list[Place]) {
    collision = level.collision;
    for place in places[1:] {
        foot = Vec3(x=place.center.x, y=place.center.y, z=place.floor + 8.0);
        up = collision.trace(foot, foot.add(Vec3(z=1024.0)), [], -1.0, True);
        top = up.end.z;
        place.roof = max(0.0, top - place.floor);
        place.sky = level_sky(level, Vec3(x=foot.x, y=foot.y, z=top - 4.0));
        if place.flags & AREA_GROUNDED == 0 {
            down = collision.trace(place.center, place.center.add(Vec3(z=-1024.0)), [], -1.0, True);
            place.floor = down.end.z;
            foot = Vec3(x=place.center.x, y=place.center.y, z=place.floor + 8.0);
        }
        kind = level.liquid_at(foot);
        if kind > 0 {
            place.liquid = kind;
            z = foot.z;
            while z < top and level.liquid_at(Vec3(x=foot.x, y=foot.y, z=z)) > 0 {
                z += 4.0;
            }
            place.surface = z;
        }
    }
}

impl level_sky(level: Level, point: Vec3) -> bool {
    leaf = level.bsp.leaves[level.locate(point)];
    for index in leaf.faces {
        if index < 0 or index >= len(level.bsp.faces) {
            continue;
        }
        face = level.bsp.faces[index];
        if face.normal.z > -0.5
            or not face.vertices
            or face.texture < 0
            or face.texture >= len(level.bsp.textures)
        {
            continue;
        }
        name = level.bsp.textures[face.texture].name.lower();
        if "sky" not in name {
            continue;
        }
        low_x = min([vertex.x for vertex in face.vertices]);
        high_x = max([vertex.x for vertex in face.vertices]);
        low_y = min([vertex.y for vertex in face.vertices]);
        high_y = max([vertex.y for vertex in face.vertices]);
        if low_x <= point.x <= high_x and low_y <= point.y <= high_y {
            return True;
        }
    }
    return False;
}

impl segment_meets(a: Vec3, b: Vec3, box: AABB) -> bool {
    near = 0.0;
    far = 1.0;
    for (start, finish, low, high) in [
        (a.x, b.x, box.mins.x, box.maxs.x),
        (a.y, b.y, box.mins.y, box.maxs.y),
        (a.z, b.z, box.mins.z, box.maxs.z),
    ] {
        span = finish - start;
        if abs(span) < 0.0001 {
            if start <= low or start >= high {
                return False;
            }
            continue;
        }
        t0 = (low - start) / span;
        t1 = (high - start) / span;
        if t0 > t1 {
            swap = t0;
            t0 = t1;
            t1 = swap;
        }
        near = max(near, t0);
        far = min(far, t1);
        if near >= far {
            return False;
        }
    }
    return True;
}

impl shut_box(world: World, level: Level, model: int) -> AABB | None {
    for door in door_parts(world) {
        if door.model == model and door.origins {
            record = level.bsp.models[model];
            shift = door.origins[0].add(nav_shut_shift(door));
            return AABB(mins=record.mins.add(shift), maxs=record.maxs.add(shift));
        }
    }
    for train in [world ->:HasTrain:->][?:Train] {
        if train.model == model {
            return train.bounds;
        }
    }
    return None;
}

impl body_inside(place: Place, box: AABB) -> bool {
    low_z = place.box.mins.z + 4.0 - 24.0;
    high_z = place.box.maxs.z - 8.0 + 32.0;
    return place.box.mins.x - 16.0 < box.maxs.x - 1.0
        and box.mins.x + 1.0 < place.box.maxs.x + 16.0
        and place.box.mins.y - 16.0 < box.maxs.y - 1.0
        and box.mins.y + 1.0 < place.box.maxs.y + 16.0
        and low_z < box.maxs.z - 1.0
        and box.mins.z + 1.0 < high_z;
}

impl body_in_mover(collision: CollisionMap, hulls: list[int], place: Place) -> bool {
    if not hulls {
        return True;
    }
    others = [index for index in range(len(collision.hulls)) if index not in hulls];
    point = Vec3(x=place.center.x, y=place.center.y, z=place.floor + 25.0);
    return collision.trace(point, point, others).start_solid;
}

impl opener_places_of(
    objective: Objective, collision: CollisionMap, mesh: NavMesh, places: list[Place]
) -> list[Place] {
    found: list[Place] = [];
    stand = mesh.locate(objective.point);
    if 0 < stand < len(places)
        and (objective.kind in ["shoot", "kill"] or within_reach(places[stand], objective))
    {
        found.append(places[stand]);
    }
    box = objective.box;
    if box is not None {
        for place in places[1:] {
            meets = place.box.mins.x <= box.maxs.x
                and box.mins.x <= place.box.maxs.x
                and place.box.mins.y <= box.maxs.y
                and box.mins.y <= place.box.maxs.y
                and place.box.mins.z <= box.maxs.z
                and box.mins.z <= place.box.maxs.z;
            if meets and place not in found {
                found.append(place);
            }
        }
    }
    if not found and objective.kind in ["touch", "press"] {
        near = objective.box
            if objective.box is not None
            else AABB(
                mins=objective.point.sub(Vec3(x=16.0, y=16.0, z=16.0)),
                maxs=objective.point.add(Vec3(x=16.0, y=16.0, z=16.0)),
            );
        for place in places[1:] {
            reaches = place.box.mins.x <= near.maxs.x + 16.0
                and near.mins.x - 16.0 <= place.box.maxs.x
                and place.box.mins.y <= near.maxs.y + 16.0
                and near.mins.y - 16.0 <= place.box.maxs.y
                and place.box.mins.z <= near.maxs.z + 24.0
                and near.mins.z - 32.0 <= place.box.maxs.z;
            if reaches {
                found.append(place);
            }
        }
    }
    if objective.kind in ["shoot", "kill"] {
        aim = objective.aim if objective.kind == "shoot" else objective.point;
        for place in places[1:] {
            eye = place.center.add(Vec3(z=collision.eye_height));
            if place in found or eye.sub(aim).length() > 1024.0 {
                continue;
            }
            seen = collision.trace(eye, aim, [], -1.0, True);
            target = objective.aim_box;
            on_target = target is not None
                and target.mins.x - 2.0 <= seen.end.x <= target.maxs.x + 2.0
                and target.mins.y - 2.0 <= seen.end.y <= target.maxs.y + 2.0
                and target.mins.z - 2.0 <= seen.end.z <= target.maxs.z + 2.0;
            if seen.fraction >= 0.99 or seen.end.sub(aim).length() < 24.0 or on_target {
                found.append(place);
            }
        }
    }
    return found;
}

impl objective_what(objective: Objective) -> str {
    item = objective.item;
    if item is not None {
        return item.rule.kind if item.rule.kind.startswith("key") else "item";
    }
    body = objective.body;
    if body is not None {
        return "monster";
    }
    if objective.door is not None {
        return "button";
    }
    if objective.train is not None {
        return "secret";
    }
    return "trigger";
}

impl read_gates(atlas: LevelGraph, world: World, level: Level, mesh: NavMesh, places: list[Place]) {
    nobody = Player();
    models: list[int] = [];
    kinds: dict[int, str] = {};
    travels: dict[int, float] = {};
    motions: dict[int, Vec3] = {};
    hulls: dict[int, list[int]] = {};
    raised: dict[int, Vec3] = {};
    bridges: list[int] = [];
    for door in door_parts(world) {
        if door.kind == "button" or door.model <= 0 {
            continue;
        }
        if door_starts_open(door) {
            if door.model not in bridges {
                bridges.append(door.model);
            }
            continue;
        }
        if door.model not in models {
            models.append(door.model);
            kinds[door.model] = "lift" if door.kind == "platform" else "door";
            travels[door.model] = -door.rest.z if door.kind == "platform" else 0.0;
            motions[door.model] = door.travel;
        }
        if door.kind == "platform" and door.state == "locked" and door.position >= 0.99 {
            raised[door.model] = door.travel;
        }
        hulls.setdefault(door.model, []).extend(door.hulls);
    }
    for train in [world ->:HasTrain:->][?:Train] {
        if train.kind == "secret" and train.model not in models {
            models.append(train.model);
            kinds[train.model] = "secret";
        }
    }
    for model in models {
        box = shut_box(world, level, model);
        if box is None {
            continue;
        }
        gate = Gate(
            model=model,
            kind=kinds[model],
            box=box,
            travel=travels.get(model, 0.0),
            motion=motions.get(model, Vec3()),
        );
        atlas +>:Guards:+> gate;
        if gate.kind != "lift" {
            for place in places[1:] {
                if place.mover == model
                    and body_inside(place, box)
                    and body_in_mover(level.collision, hulls.get(model, []), place)
                {
                    gate +>:Bars:+> place;
                }
            }
        }
        if not mover_blocked(world, model, nobody) {
            continue;
        }
        token = "open:" + str(model);
        gate.needs = [token];
        stands = box;
        if model in raised {
            stands = AABB(mins=box.mins.add(raised[model]), maxs=box.maxs.add(raised[model]));
        }
        swept = AABB(
            mins=stands.mins.sub(Vec3(x=16.0, y=16.0, z=32.0)),
            maxs=stands.maxs.add(Vec3(x=16.0, y=16.0, z=24.0)),
        );
        for place in places[1:] {
            for move in [edge place ->:Move:->] {
                if move.kind in [TRAVEL_TELEPORT, TRAVEL_JUMPPAD]
                    or (move.kind == TRAVEL_ELEVATOR and gate.kind != "secret")
                {
                    continue;
                }
                through = (move.start.z > box.maxs.z - 8.0 and move.finish.z < box.mins.z)
                    or (move.start.z < box.mins.z and move.finish.z > box.maxs.z - 8.0);
                if not through
                    and (
                        place.mover == model
                        or (0 < move.to < len(places) and places[move.to].mover == model)
                    )
                {
                    continue;
                }
                if move.gate == 0 and segment_meets(move.start, move.finish, swept) {
                    move.gate = model;
                }
            }
        }
        objectives = mover_objectives(world, model, nobody);
        hits = counter_hits(objectives);
        for objective in objectives {
            what = objective_what(objective);
            given = token;
            if objective.kind == "pickup" and what.startswith("key") {
                given = what;
                gate.needs = [need for need in gate.needs if need != token];
                if what not in gate.needs {
                    gate.needs.append(what);
                }
            }
            done_from = opener_places_of(objective, level.collision, mesh, places);
            needs = opened_with(objective)
                + add_counter_input(atlas, objective, hits, what, done_from);
            opener = Opener(
                kind=objective.kind, token=given, point=objective.point, what=what, needs=needs
            );
            atlas +>:Offers:+> opener;
            for place in done_from {
                opener +>:DoneFrom:+> place;
            }
        }
    }
    read_bridges(atlas, world, level, mesh, places, bridges);
}

impl read_bridges(
    atlas: LevelGraph,
    world: World,
    level: Level,
    mesh: NavMesh,
    places: list[Place],
    models: list[int],
) {
    nobody = Player();
    ridden: set[int] = set();
    for place in places[1:] {
        for move in [edge place ->:Move:->] {
            if move.kind == TRAVEL_ELEVATOR {
                ridden.add(move.model);
            }
        }
    }
    for model in models {
        if model in ridden {
            continue;
        }
        box = shut_box(world, level, model);
        if box is None {
            continue;
        }
        on = [place for place in places[1:] if place.mover == model and standing_on(place, box)];
        if not on {
            continue;
        }
        token = "open:" + str(model);
        gate = Gate(model=model, kind="bridge", needs=[token], box=box);
        atlas +>:Guards:+> gate;
        for place in on {
            gate +>:Bars:+> place;
        }
        for inside in places[1:] {
            if inside.mover != model or inside in on {
                continue;
            }
            for top in on {
                over = inside.box.mins.x - 16.0 <= top.box.maxs.x
                    and top.box.mins.x <= inside.box.maxs.x + 16.0
                    and inside.box.mins.y - 16.0 <= top.box.maxs.y
                    and top.box.mins.y <= inside.box.maxs.y + 16.0;
                if over and top.floor > inside.floor {
                    inside +>:Move(
                        kind=TRAVEL_ELEVATOR,
                        to=top.area,
                        must=True,
                        model=model,
                        start=inside.center,
                        finish=top.center,
                    ):+> top;
                }
            }
        }
        objectives = mover_objectives(world, model, nobody, True);
        hits = counter_hits(objectives);
        for objective in objectives {
            what = objective_what(objective);
            given = token;
            if objective.kind == "pickup" and what.startswith("key") {
                given = what;
                gate.needs = [what];
            }
            done_from = opener_places_of(objective, level.collision, mesh, places);
            needs = opened_with(objective)
                + add_counter_input(atlas, objective, hits, what, done_from);
            opener = Opener(
                kind=objective.kind, token=given, point=objective.point, what=what, needs=needs
            );
            atlas +>:Offers:+> opener;
            for place in done_from {
                opener +>:DoneFrom:+> place;
            }
        }
    }
}

impl shot_through_gates(atlas: LevelGraph, level: Level) {
    gates = [gate for gate in [atlas ->:Guards:->][?:Gate] if gate.needs];
    for opener in [atlas ->:Offers:->][?:Opener] {
        if opener.kind != "shoot" {
            continue;
        }
        froms = [place for place in [opener ->:DoneFrom:->][?:Place]];
        if not froms {
            continue;
        }
        for gate in gates {
            if opener.token in gate.needs {
                continue;
            }
            inner = AABB(
                mins=gate.box.mins.add(Vec3(x=1.0, y=1.0, z=1.0)),
                maxs=gate.box.maxs.sub(Vec3(x=1.0, y=1.0, z=1.0)),
            );
            if inner.mins.x > inner.maxs.x
                or inner.mins.y > inner.maxs.y
                or inner.mins.z > inner.maxs.z
            {
                continue;
            }
            blocked = True;
            for place in froms {
                eye = place.center.add(Vec3(z=level.collision.eye_height));
                if not segment_meets(eye, opener.point, inner) {
                    blocked = False;
                    break;
                }
            }
            if blocked {
                for need in gate.needs {
                    if need not in opener.needs {
                        opener.needs.append(need);
                    }
                }
            }
        }
    }
}

impl train_legs(train: Train) -> list[TrainLeg] {
    route = train.current spawn TrainRoute();
    points = route.points;
    boxes: list[AABB] = [];
    for point in points {
        shift = point.origin.sub(train.anchor);
        boxes.append(AABB(mins=train.bounds.mins.add(shift), maxs=train.bounds.maxs.add(shift)));
    }
    legs: list[TrainLeg] = [];
    for k in range(len(points)) {
        ahead = [point for point in [points[k] ->:TrackNext:->][?:TrackPoint] if point in points];
        box = boxes[k];
        legs.append(TrainLeg(box=box, low=box.maxs.z, high=box.maxs.z));
        if not ahead or ahead[0].teleport {
            continue;
        }
        there = boxes[points.index(ahead[0])];
        swept = AABB(
            mins=Vec3(
                x=min(box.mins.x, there.mins.x),
                y=min(box.mins.y, there.mins.y),
                z=min(box.mins.z, there.mins.z),
            ),
            maxs=Vec3(
                x=max(box.maxs.x, there.maxs.x),
                y=max(box.maxs.y, there.maxs.y),
                z=max(box.maxs.z, there.maxs.z),
            ),
        );
        legs.append(
            TrainLeg(
                box=swept, low=min(box.maxs.z, there.maxs.z), high=max(box.maxs.z, there.maxs.z)
            ),
        );
    }
    return legs;
}

impl train_rider(collision: CollisionMap, hulls: list[int], place: Place, leg: TrainLeg) -> bool {
    box = leg.box;
    gap_x = max(0.0, box.mins.x - place.box.maxs.x, place.box.mins.x - box.maxs.x);
    gap_y = max(0.0, box.mins.y - place.box.maxs.y, place.box.mins.y - box.maxs.y);
    if gap_x <= 16.0 and gap_y <= 16.0 {
        return leg.low - 18.0 <= place.floor <= leg.high + 18.0;
    }
    if gap_x > EXTRACT_TRAIN_REACH
        or gap_y > EXTRACT_TRAIN_REACH
        or place.floor < leg.low - EXTRACT_TRAIN_REACH
        or place.floor > leg.high + 40.0
    {
        return False;
    }
    top = min(max(place.floor, leg.low), leg.high);
    z = max(place.floor, top) + 32.0;
    middle = box.mins.add(box.maxs).scale(0.5);
    start = Vec3(
        x=min(max(middle.x, place.box.mins.x), place.box.maxs.x),
        y=min(max(middle.y, place.box.mins.y), place.box.maxs.y),
        z=z,
    );
    finish = Vec3(
        x=min(max(start.x, box.mins.x), box.maxs.x),
        y=min(max(start.y, box.mins.y), box.maxs.y),
        z=z,
    );
    across = collision.trace(start, finish, hulls);
    return not across.start_solid and across.fraction >= 1.0;
}

impl read_trains(
    atlas: LevelGraph, world: World, level: Level, mesh: NavMesh, places: list[Place]
) {
    trains = [train for train in [world ->:HasTrain:->][?:Train] if train.kind == "train"];
    if not trains {
        return;
    }
    legs: list[list[TrainLeg]] = [train_legs(train) for train in trains];
    group = list(range(len(trains)));
    for i in range(len(trains)) {
        for j in range(i + 1, len(trains)) {
            beside = False;
            for a in legs[i] {
                for b in legs[j] {
                    near = a.box.mins.x - 32.0 <= b.box.maxs.x
                        and b.box.mins.x - 32.0 <= a.box.maxs.x
                        and a.box.mins.y - 32.0 <= b.box.maxs.y
                        and b.box.mins.y - 32.0 <= a.box.maxs.y;
                    if near and a.low - 18.0 <= b.high and b.low - 18.0 <= a.high {
                        beside = True;
                    }
                }
            }
            if beside {
                was = group[j];
                for k in range(len(group)) {
                    if group[k] == was {
                        group[k] = group[i];
                    }
                }
            }
        }
    }
    riders: list[list[Place]] = [];
    for index in range(len(trains)) {
        on: list[Place] = [];
        for place in places[1:] {
            if place.deadly {
                continue;
            }
            for leg in legs[index] {
                if train_rider(level.collision, trains[index].hulls, place, leg) {
                    on.append(place);
                    break;
                }
            }
        }
        riders.append(on);
    }
    rides = 0;
    for index in range(len(trains)) {
        train = trains[index];
        objectives = train_objectives(world, train);
        if objectives {
            token = "open:" + str(train.model);
            gate = Gate(
                model=train.model,
                kind="train",
                needs=[token],
                box=AABB(
                    mins=train.bounds.mins.add(train.motion),
                    maxs=train.bounds.maxs.add(train.motion),
                ),
            );
            atlas +>:Guards:+> gate;
            for objective in objectives {
                opener = Opener(
                    kind=objective.kind,
                    token=token,
                    point=objective.point,
                    what=objective_what(objective),
                    needs=opened_with(objective),
                );
                atlas +>:Offers:+> opener;
                for place in opener_places_of(objective, level.collision, mesh, places) {
                    opener +>:DoneFrom:+> place;
                }
            }
        }
    }
    for index in range(len(trains)) {
        for other in range(len(trains)) {
            if group[other] != group[index] {
                continue;
            }
            for rider in riders[index] {
                for fellow in riders[other] {
                    if rider is fellow {
                        continue;
                    }
                    rider +>:Move(
                        kind=TRAVEL_ELEVATOR,
                        to=fellow.area,
                        must=True,
                        model=trains[index].model,
                        start=rider.center,
                        finish=fellow.center,
                        gate=trains[other].model if other != index else 0,
                    ):+> fellow;
                    rides += 1;
                }
            }
        }
    }
    atlas.notes.append("trains " + str(len(trains)) + ", rides " + str(rides));
}

impl add_counter_input(
    atlas: LevelGraph,
    objective: Objective,
    hits: dict[str, list[str]],
    what: str,
    done_from: list[Place],
) -> list[str] {
    hit = objective_hit(objective);
    if objective.counter is None or hit not in hits {
        return [];
    }
    single = Opener(kind=objective.kind, token=hit, point=objective.point, what=what);
    atlas +>:Offers:+> single;
    for place in done_from {
        single +>:DoneFrom:+> place;
    }
    return [name for name in hits[hit]];
}

impl standing_on(place: Place, box: AABB) -> bool {
    over = box.mins.x - 16.0 <= place.center.x <= box.maxs.x + 16.0
        and box.mins.y - 16.0 <= place.center.y <= box.maxs.y + 16.0;
    return over and abs(place.floor - box.maxs.z) <= 18.0;
}

impl share_openers(atlas: LevelGraph, level: Level) {
    names: dict[int, str] = {};
    for entity in level.bsp.entities {
        model = entity.fields.get("model", "");
        name = entity.fields.get("targetname", "");
        if model.startswith("*") and name {
            names[int(model[1:])] = name;
        }
    }
    openers = [atlas ->:Offers:->][?:Opener];
    given = set([opener.token for opener in openers]);
    for gate in [atlas ->:Guards:->][?:Gate] {
        token = "open:" + str(gate.model);
        if token not in gate.needs or token in given or gate.model not in names {
            continue;
        }
        for other in [atlas ->:Guards:->][?:Gate] {
            if other is gate or names.get(other.model, "") != names[gate.model] {
                continue;
            }
            for opener in openers {
                if opener.token != "open:" + str(other.model) {
                    continue;
                }
                shared = Opener(
                    kind=opener.kind, token=token, point=opener.point, what=opener.what
                );
                atlas +>:Offers:+> shared;
                for place in [opener ->:DoneFrom:->][?:Place] {
                    shared +>:DoneFrom:+> place;
                }
            }
        }
    }
}

impl opened_with(objective: Objective) -> list[str] {
    door = objective.door;
    if objective.kind == "touch"
        and door is not None
        and door.kind == "door"
        and not door.unlocked
    {
        return list(door.keys);
    }
    return [];
}

impl objective_hit(objective: Objective) -> str {
    door = objective.door;
    if door is not None and door.kind == "button" {
        return "hit:" + str(door.model);
    }
    return "hit:"
        + str(int(objective.point.x))
        + "_"
        + str(int(objective.point.y))
        + "_"
        + str(int(objective.point.z));
}

impl counter_hits(objectives: list[Objective]) -> dict[str, list[str]] {
    groups: list[list[Objective]] = [];
    counters: list[Signal] = [];
    for objective in objectives {
        counter = objective.counter;
        if counter is None {
            continue;
        }
        if counter not in counters {
            counters.append(counter);
            groups.append([]);
        }
        groups[counters.index(counter)].append(objective);
    }
    found: dict[str, list[str]] = {};
    for index in range(len(counters)) {
        tokens: list[str] = [];
        for objective in groups[index] {
            hit = objective_hit(objective);
            if hit not in tokens {
                tokens.append(hit);
            }
        }
        if len(tokens) < 2 or len(tokens) > counters[index].remaining {
            continue;
        }
        for hit in tokens {
            found[hit] = tokens;
        }
    }
    return found;
}

impl exit_place_to(place: Place, portal: LevelExit) {
    try {
        destination = exit_map(portal.destination);
    } except ValueError {
        return;
    }
    if destination not in place.exits {
        place.exits.append(destination);
    }
}

impl within_reach(place: Place, objective: Objective) -> bool {
    low = objective.point.z;
    high = objective.point.z;
    box = objective.box;
    if box is not None {
        low = box.mins.z;
        high = box.maxs.z;
    }
    return place.box.mins.z - 24.0 <= high and low <= place.box.maxs.z + 32.0 + EXTRACT_JUMP_REACH;
}

impl read_exits(atlas: LevelGraph, world: World, level: Level, mesh: NavMesh, places: list[Place]) {
    portals = [world ->:HasExit:->][?:LevelExit];
    found_any = False;
    for portal in portals {
        if not portal.volume.bounds {
            fired = exit_objectives(world, portal);
            kinds = sorted(set([objective.kind for objective in fired]));
            atlas.notes.append(
                "exit to "
                    + portal.destination
                    + " fired by "
                    + (" ".join(kinds) if kinds else "nothing found"),
            );
            for objective in fired {
                reached = opener_places_of(objective, level.collision, mesh, places);
                box = objective.box;
                ridden = False;
                if not reached and box is not None {
                    reached = ridden_places(atlas, box, places);
                    ridden = True;
                }
                for place in reached {
                    place.way_out = True;
                    exit_place_to(place, portal);
                    found_any = True;
                    if ridden {
                        for gate in [atlas ->:Guards:->][?:Gate] {
                            if gate.model == place.mover {
                                for need in gate.needs {
                                    if need not in place.exit_needs {
                                        place.exit_needs.append(need);
                                    }
                                }
                            }
                        }
                    }
                }
            }
            continue;
        }
        box = portal.volume.bounds[0];
        for place in places[1:] {
            meets = place.box.mins.x <= box.maxs.x + 16.0
                and box.mins.x - 16.0 <= place.box.maxs.x
                and place.box.mins.y <= box.maxs.y + 16.0
                and box.mins.y - 16.0 <= place.box.maxs.y
                and place.box.mins.z <= box.maxs.z + 24.0
                and box.mins.z - 32.0 <= place.box.maxs.z;
            if meets {
                place.way_out = True;
                exit_place_to(place, portal);
                found_any = True;
            }
        }
        if not portal.contact {
            for objective in exit_objectives(world, portal) {
                opener = Opener(
                    kind=objective.kind,
                    token="exit",
                    point=objective.point,
                    what=objective_what(objective),
                );
                atlas +>:Offers:+> opener;
                for place in opener_places_of(objective, level.collision, mesh, places) {
                    opener +>:DoneFrom:+> place;
                }
            }
        }
    }
    atlas.arena = not found_any;
}

impl ridden_places(atlas: LevelGraph, box: AABB, places: list[Place]) -> list[Place] {
    found: list[Place] = [];
    for gate in [atlas ->:Guards:->][?:Gate] {
        if gate.motion.length() < 1.0 {
            continue;
        }
        for place in places[1:] {
            if place.mover != gate.model {
                continue;
            }
            low = place.box.mins.add(gate.motion);
            high = place.box.maxs.add(gate.motion);
            meets = low.x - 16.0 <= box.maxs.x
                and box.mins.x <= high.x + 16.0
                and low.y - 16.0 <= box.maxs.y
                and box.mins.y <= high.y + 16.0
                and low.z - 24.0 <= box.maxs.z
                and box.mins.z <= high.z + 32.0;
            if meets {
                found.append(place);
            }
        }
    }
    return found;
}

impl read_things(
    atlas: LevelGraph, world: World, level: Level, mesh: NavMesh, places: list[Place]
) {
    starts: list[list[float]] = [];
    for entity in level.bsp.entities {
        name = entity.fields.get("classname", "");
        parts = entity.fields.get("origin", "").split();
        if len(parts) != 3 {
            continue;
        }
        point = Vec3(x=float(parts[0]), y=float(parts[1]), z=float(parts[2]));
        yaw = float(entity.fields.get("angle", "0") or "0");
        if name in ["info_player_start", "info_player_deathmatch"] {
            named = 1.0 if entity.fields.get("targetname", "") else 0.0;
            rank = named + (2.0 if name == "info_player_deathmatch" else 0.0);
            starts.append([rank, point.x, point.y, point.z, yaw]);
            continue;
        }
        wanted = name.startswith("monster_")
            or name.startswith("item_")
            or name.startswith("weapon_")
            or name.startswith("ammo_")
            or name.startswith("key_");
        if not wanted {
            continue;
        }
        thing = Thing(
            classname=name,
            game=entity.fields.get("asset_game", level.bsp.game)
                if level.bsp.game == "passion"
                else level.bsp.game,
            point=point,
            spawnflags=int(float(entity.fields.get("spawnflags", "0") or "0")),
            yaw=yaw,
        );
        atlas +>:Contains:+> thing;
        found = mesh.locate(point.add(Vec3(z=8.0)));
        if 0 < found < len(places) {
            thing +>:StandsIn:+> places[found];
        }
    }
    if starts {
        best = starts[0];
        for start in starts {
            if start[0] < best[0] {
                best = start;
            }
        }
        atlas.start_yaw = best[4];
        found = mesh.locate(Vec3(x=best[1], y=best[2], z=best[3]));
        if 0 < found < len(places) {
            places[found].start = True;
        }
    }
}
