impl graph_aas(atlas: LevelGraph, tree_from: Aas | None = None) -> Aas {
    aas = Aas();
    places = graph_places(atlas);
    count = max([place.area for place in places] + [0]) + 1;
    by_area: list[Place | None] = [None for _ in range(count)];
    for place in places {
        by_area[place.area] = place;
    }
    aas.areas.append(AasArea(center=Vec3(), mins=Vec3(), maxs=Vec3()));
    aas.reaches.append(AasReach(area=0, start=Vec3(), finish=Vec3(), kind=0, time=0));
    boxes: list[AABB] = [AABB(mins=Vec3(), maxs=Vec3())];
    for area in range(1, count) {
        place = by_area[area];
        if place is None {
            aas.areas.append(AasArea(center=Vec3(), mins=Vec3(), maxs=Vec3()));
            boxes.append(
                AABB(mins=Vec3(x=1.0e9, y=1.0e9, z=1.0e9), maxs=Vec3(x=1.0e9, y=1.0e9, z=1.0e9))
            );
            continue;
        }
        info = AasArea(
            center=place.center,
            mins=place.box.mins,
            maxs=place.box.maxs,
            flags=place.flags,
            contents=place.contents,
            presence=PRESENCE_NORMAL,
        );
        info.first_reach = len(aas.reaches);
        for move in [edge place ->:Move:->] {
            if move.fall or move.to <= 0 {
                continue;
            }
            aas.reaches.append(
                AasReach(
                    area=move.to,
                    start=move.start,
                    finish=move.finish,
                    kind=move.kind,
                    time=move.time,
                    face_num=move.face_num or (move.model if move.kind == TRAVEL_ELEVATOR else 0),
                    edge_num=move.edge_num,
                ),
            );
        }
        info.reach_count = len(aas.reaches) - info.first_reach;
        aas.areas.append(info);
        boxes.append(place.box);
    }
    if tree_from is not None {
        aas.normals = tree_from.normals;
        aas.dists = tree_from.dists;
        aas.node_planes = tree_from.node_planes;
        aas.front = tree_from.front;
        aas.back = tree_from.back;
        return aas;
    }
    aas.normals.append(Vec3(z=1.0));
    aas.dists.append(-1000000.0);
    aas.node_planes = [0, 0];
    aas.front = [0, 0];
    aas.back = [0, 0];
    tree = NavTree(aas=aas, boxes=boxes);
    live = [area for area in range(1, count) if by_area[area] is not None];
    top = tree.build(live);
    aas.front[1] = top;
    aas.back[1] = top;
    return aas;
}

impl graph_from_aas(aas: Aas, level: Level) -> LevelGraph {
    atlas = LevelGraph(name=level.name, game=level.bsp.game);
    atlas.notes.append("imported from the level's AAS file: " + str(len(aas.areas) - 1) + " areas");
    places: list[Place] = [Place(area=0)];
    for index in range(1, len(aas.areas)) {
        info = aas.areas[index];
        place = Place(
            area=index,
            center=info.center,
            box=AABB(mins=info.mins, maxs=info.maxs),
            flags=info.flags,
            contents=info.contents,
        );
        place.floor = info.mins.z;
        if info.contents & AREACONTENTS_MOVER != 0 {
            place.mover = info.contents >> AREACONTENTS_MODELNUMSHIFT;
        }
        places.append(place);
        atlas +>:Holds:+> place;
    }
    for index in range(1, len(aas.areas)) {
        info = aas.areas[index];
        for r in range(info.first_reach, info.first_reach + info.reach_count) {
            reach = aas.reaches[r];
            if 0 < reach.area < len(places) {
                places[index] +>:Move(
                    kind=reach.kind,
                    to=reach.area,
                    model=reach.face_num & 65535 if reach.kind == TRAVEL_ELEVATOR else 0,
                    start=reach.start,
                    finish=reach.finish,
                    time=reach.time,
                    face_num=reach.face_num,
                    edge_num=reach.edge_num,
                ):+> places[reach.area];
            }
        }
    }
    return atlas;
}

impl route_time(mesh: NavMesh, origin: Vec3, goal: Vec3) -> int {
    from_area = mesh.locate(origin);
    goal_area = mesh.locate(goal);
    if from_area == 0 or goal_area == 0 {
        return -1;
    }
    if from_area == goal_area {
        return 0;
    }
    times = mesh.times_to(goal_area);
    return times[from_area] if times[from_area] < UNREACHED else -1;
}

impl Descend.leave with NavArea entry {
    if here.index == self.goal {
        disengage;
    }
    if self.times[here.index] >= UNREACHED or len(self.legs) >= len(self.times) {
        self.lost = True;
        disengage;
    }
    best: Passage | None = None;
    least = UNREACHED;
    for passage in [here ->:Exits:->][?:Passage] {
        if self.times[passage.target] >= UNREACHED or passage.flags & ~self.allowed != 0 {
            continue;
        }
        left = passage.cost + self.times[passage.target];
        if left < least {
            least = left;
            best = passage;
        }
    }
    if best is None {
        self.lost = True;
        disengage;
    }
    visit best;
}

impl Descend.cross with Passage entry {
    self.legs.append(Leg(start=here.start, finish=here.finish, kind=here.kind, time=here.cost));
    visit [here ->:Enters:->];
}

impl route_legs(mesh: NavMesh, origin: Vec3, goal: Vec3) -> list[Leg] | None {
    from_area = mesh.locate(origin);
    goal_area = mesh.locate(goal);
    if from_area == 0 or goal_area == 0 {
        return None;
    }
    if from_area == goal_area {
        return [];
    }
    times = mesh.times_to(goal_area);
    if times[from_area] >= UNREACHED {
        return None;
    }
    walked = mesh.areas[from_area] spawn Descend(times=times, goal=goal_area);
    return None if walked.lost else walked.legs;
}

impl route_corners(origin: Vec3, legs: list[Leg], goal: Vec3) -> list[Vec3] {
    found = [origin];
    for leg in legs {
        found.append(leg.start);
        found.append(leg.finish);
    }
    found.append(goal);
    return found;
}

impl legs_count(legs: list[Leg]) -> list[int] {
    counts = [0, 0, 0, 0];
    for leg in legs {
        if leg.kind == TRAVEL_WALK {
            counts[0] += 1;
        } elif leg.kind == TRAVEL_BARRIERJUMP {
            counts[1] += 1;
        } elif leg.kind == TRAVEL_WALKOFFLEDGE {
            counts[2] += 1;
        } else {
            counts[3] += 1;
        }
    }
    return counts;
}
