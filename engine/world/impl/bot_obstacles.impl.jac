impl mover_offset(collision: CollisionMap, model: int) -> Vec3 {
    for i in range(len(collision.models)) {
        if collision.models[i] == model {
            return collision.offsets[i];
        }
    }
    return Vec3();
}

impl model_box(bsp: Bsp, collision: CollisionMap, model: int) -> AABB | None {
    if model <= 0 or model >= len(bsp.models) {
        return None;
    }
    record = bsp.models[model];
    offset = mover_offset(collision, model);
    return AABB(mins=record.mins.add(offset), maxs=record.maxs.add(offset));
}

impl activator_movedir(angle: float) -> Vec3 {
    if angle == -1.0 {
        return Vec3(z=1.0);
    }
    if angle == -2.0 {
        return Vec3(z=-1.0);
    }
    return forward_from(math.radians(angle), 0.0);
}

impl brush_model(fields: dict[str, str]) -> int {
    name = fields.get("model", "");
    return int(name[1:]) if name.startswith("*") and name[1:].isdigit() else 0;
}

impl reachable_area_below(
    mesh: NavMesh, start: Vec3, depth: float, last: bool = False
) -> tuple[int, Vec3] {
    crossed = mesh.aas.trace_areas(start, start.sub(Vec3(z=depth)), 10);
    if last {
        crossed.reverse();
    }
    for found in crossed {
        if mesh.aas.areas[found[0]].reach_count > 0 {
            return found;
        }
    }
    return (0, Vec3());
}

impl touch_distance(box: AABB, movedir: Vec3, with_body: bool) -> float {
    size = box.maxs.sub(box.mins);
    dist = (abs(movedir.x) * size.x + abs(movedir.y) * size.y + abs(movedir.z) * size.z) * 0.5;
    if with_body {
        dist += abs(movedir.x) * (CROUCH_MAXS.x if movedir.x < 0.0 else -CROUCH_MINS.x);
        dist += abs(movedir.y) * (CROUCH_MAXS.y if movedir.y < 0.0 else -CROUCH_MINS.y);
        dist += abs(movedir.z) * (CROUCH_MAXS.z if movedir.z < 0.0 else -CROUCH_MINS.z);
    }
    return dist;
}

impl pressed_box(goal: BotGoal, movedir: Vec3) {
    goal.maxs = goal.maxs.add(
        Vec3(
            x=abs(movedir.x) if movedir.x < 0.0 else 0.0,
            y=abs(movedir.y) if movedir.y < 0.0 else 0.0,
            z=abs(movedir.z) if movedir.z < 0.0 else 0.0,
        ),
    );
    goal.mins = goal.mins.add(
        Vec3(
            x=abs(movedir.x) if movedir.x >= 0.0 else 0.0,
            y=abs(movedir.y) if movedir.y >= 0.0 else 0.0,
            z=abs(movedir.z) if movedir.z >= 0.0 else 0.0,
        ),
    );
}

impl button_goal(
    fields: dict[str, str],
    model: int,
    bsp: Bsp,
    collision: CollisionMap,
    mesh: NavMesh,
    origin: Vec3,
    eye: Vec3,
    area: int,
    found: ActivateGoal,
) -> bool {
    box = model_box(bsp, collision, model);
    if box is None {
        return False;
    }
    found.shoot = False;
    found.target = Vec3();
    found.entity = model;
    movedir = activator_movedir(atof(fields.get("angle", "0")));
    middle = box.mins.add(box.maxs).scale(0.5);
    if atof(fields.get("health", "0")) != 0.0 {
        face = middle.sub(movedir.scale(touch_distance(box, movedir, False)));
        found.target = face;
        found.shoot = True;
        sight = collision.trace_point(eye, face);
        if sight.fraction >= 1.0 or sight.model == model {
            found.goal = BotGoal(origin=origin, area=area);
            return True;
        }
        front = middle.sub(movedir.scale(touch_distance(box, movedir, True)));
        spot = reachable_area_below(mesh, front.add(Vec3(z=24.0)), 512.0, True);
        if spot[0] == 0 {
            return False;
        }
        found.goal = BotGoal(
            origin=spot[1],
            area=spot[0],
            mins=Vec3(x=8.0, y=8.0, z=8.0),
            maxs=Vec3(x=-8.0, y=-8.0, z=-8.0),
        );
        pressed_box(found.goal, movedir);
        return True;
    }
    front = middle.sub(movedir.scale(touch_distance(box, movedir, True)));
    spot = reachable_area_below(mesh, front.add(Vec3(z=24.0)), 100.0);
    if spot[0] == 0 {
        return False;
    }
    found.goal = BotGoal(
        origin=middle, area=spot[0], mins=box.mins.sub(middle), maxs=box.maxs.sub(middle)
    );
    pressed_box(found.goal, movedir);
    return True;
}

impl door_goal(
    model: int, bsp: Bsp, collision: CollisionMap, origin: Vec3, area: int, found: ActivateGoal
) -> bool {
    box = model_box(bsp, collision, model);
    if box is None {
        return False;
    }
    found.target = box.mins.add(box.maxs).scale(0.5);
    found.shoot = True;
    found.entity = model;
    found.goal = BotGoal(origin=origin, area=area);
    return True;
}

impl trigger_goal(
    model: int, bsp: Bsp, collision: CollisionMap, mesh: NavMesh, found: ActivateGoal
) -> bool {
    box = model_box(bsp, collision, model);
    if box is None {
        return False;
    }
    found.shoot = False;
    found.target = Vec3();
    middle = box.mins.add(box.maxs).scale(0.5);
    spot = reachable_area_below(mesh, middle.add(Vec3(z=24.0)), 100.0);
    if spot[0] == 0 {
        return False;
    }
    found.entity = model;
    found.goal = BotGoal(
        origin=middle, area=spot[0], mins=box.mins.sub(middle), maxs=box.maxs.sub(middle)
    );
    return True;
}

impl FindActivator.begin with World entry {
    visit [here ->:HasDoor:->];
}

impl FindActivator.entity_of(model: int) -> int {
    for index in range(len(self.bsp.entities)) {
        if brush_model(self.bsp.entities[index].fields) == model {
            return index;
        }
    }
    return 0;
}

impl FindActivator.obstacle with Door entry {
    if self.resolved {
        return;
    }
    parts = [here];
    parts.extend([here ->:DoorMember:->][?:Door]);
    if self.model not in [part.model for part in parts] {
        return;
    }
    self.resolved = True;
    index = self.entity_of(self.model);
    if index == 0 {
        return;
    }
    fields = self.bsp.entities[index].fields;
    classname = fields.get("classname", "");
    if classname == "func_door" {
        if atof(fields.get("health", "0")) != 0.0 {
            if door_goal(self.model, self.bsp, self.collision, self.origin, self.area, self.found) {
                self.entity = index;
            }
            return;
        }
        if atoi(fields.get("spawnflags", "0")) & 1
            or here.position != 0.0
            or here.state != "closed"
        {
            return;
        }
        self.store_areas();
    }
    if classname == "func_button" or not fields.get("targetname", "") {
        return;
    }
    visit [here.activation];
}

impl FindActivator.store_areas {
    box = model_box(self.bsp, self.collision, self.model);
    if box is None {
        return;
    }
    touched = [
        area
        for area in self.mesh.aas.box_areas(box.mins, box.maxs, MAX_ACTIVATEAREAS * 2)
        if self.mesh.aas.areas[area].contents & AREACONTENTS_MOVER
    ];
    routed = [area for area in touched if self.mesh.aas.areas[area].reach_count > 0];
    others = [area for area in touched if self.mesh.aas.areas[area].reach_count == 0];
    self.found.areas = (routed + others)[0:MAX_ACTIVATEAREAS];
}

impl FindActivator.sources(signal: Signal) -> list[Signal] {
    ordered: list[Signal] = [];
    for source in [signal <-:Targets:<-][?:Signal] {
        if not source.entities {
            continue;
        }
        index = 0;
        while index < len(ordered) and ordered[index].entities[0] <= source.entities[0] {
            index += 1;
        }
        ordered.insert(index, source);
    }
    return ordered;
}

impl FindActivator.at_it_already -> bool {
    top = self.top;
    return top is not None
        and top.entity == self.found.entity
        and top.time > self.now
        and top.start_time < self.now - 2.0;
}

impl FindActivator.within_reach -> bool {
    if self.area == 0 or self.mesh.aas.areas[self.area].reach_count == 0 {
        return True;
    }
    self.found.enable_areas(self.mesh, False);
    self.mesh.times_to(self.found.goal.area, self.flags);
    t = area_travel_time(self.mesh, self.area, self.origin, self.found.goal.area, self.flags);
    if t == 0 {
        return False;
    }
    self.found.time = self.now + float(t) * 0.01 + 5.0;
    return True;
}

impl FindActivator.activators with Signal entry {
    sources = self.sources(here);
    index = self.resume;
    self.resume = 0;
    while index < len(sources) {
        source = sources[index];
        index += 1;
        fields = self.bsp.entities[source.entities[0]].fields;
        classname = fields.get("classname", "");
        model = brush_model(fields);
        if classname in ["func_button", "trigger_multiple"] {
            built = button_goal(
                fields,
                model,
                self.bsp,
                self.collision,
                self.mesh,
                self.origin,
                self.eye,
                self.area,
                self.found,
            )
                if classname == "func_button"
                else trigger_goal(model, self.bsp, self.collision, self.mesh, self.found);
            if built and not self.at_it_already() and self.within_reach() {
                self.entity = source.entities[0];
                disengage;
            }
        } elif classname in ["target_relay", "target_delay"]
            and fields.get("targetname", "")
            and len(self.trail) < 9
        {
            self.trail.append((here, index));
            visit [source];
            return;
        }
    }
    if self.trail {
        back = self.trail.pop();
        self.resume = back[1];
        visit [back[0]];
    }
}

impl activate_weapon(armed: list[int]) -> int {
    for slot in [2, 3, 8, 6, 7, 5, 9] {
        if slot in armed {
            return slot;
        }
    }
    return -1;
}
