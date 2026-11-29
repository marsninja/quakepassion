impl set_travel_gravity(gravity: float) {
    _travel.gravity = gravity if gravity > 0.0 else 800.0;
}

impl TravelResult.speed_scale -> float {
    return max(0.0, min(1.0, self.speed / 400.0));
}

impl reachability_time(kind: int) -> float {
    if kind in [TRAVEL_ELEVATOR, TRAVEL_JUMPPAD, TRAVEL_FUNCBOB] {
        return 10.0;
    }
    if kind in [TRAVEL_LADDER, TRAVEL_ROCKETJUMP, TRAVEL_BFGJUMP] {
        return 6.0;
    }
    if kind in [
        TRAVEL_WALK,
        TRAVEL_CROUCH,
        TRAVEL_BARRIERJUMP,
        TRAVEL_WALKOFFLEDGE,
        TRAVEL_JUMP,
        TRAVEL_SWIM,
        TRAVEL_WATERJUMP,
        TRAVEL_TELEPORT,
    ]
    {
        return 5.0;
    }
    return 8.0;
}

impl special_travel(kind: int) -> bool {
    return kind in [
        TRAVEL_LADDER,
        TRAVEL_ELEVATOR,
        TRAVEL_ROCKETJUMP,
        TRAVEL_BFGJUMP,
        TRAVEL_FUNCBOB,
        TRAVEL_WATERJUMP,
    ];
}

impl flat_toward(origin: Vec3, point: Vec3) -> tuple[Vec3, float] {
    gap = Vec3(x=point.x - origin.x, y=point.y - origin.y);
    distance = gap.length();
    if distance < 0.000001 {
        return (Vec3(), 0.0);
    }
    return (gap.scale(1.0 / distance), distance);
}

impl angle_gap(a: float, b: float) -> float {
    value = (a - b) % 360.0;
    return value - 360.0 if value >= 180.0 else value;
}

impl yaw_of(direction: Vec3) -> float {
    return math.degrees(math.atan2(direction.y, direction.x)) % 360.0;
}

impl pitch_of(direction: Vec3) -> float {
    flat = math.sqrt(direction.x * direction.x + direction.y * direction.y);
    return -math.degrees(math.atan2(direction.z, flat));
}

impl bodies_overlap(origin: Vec3, other: Vec3) -> bool {
    return abs(origin.x - other.x) < 30.0
        and abs(origin.y - other.y) < 30.0
        and abs(origin.z - other.z) < 56.0;
}

impl check_blocked(
    collision: CollisionMap, origin: Vec3, direction: Vec3, bodies: list[Vec3], result: TravelResult
) {
    mins = collision.hull_mins.add(Vec3());
    maxs = collision.hull_maxs.add(Vec3());
    if abs(direction.z) < 0.7 {
        mins.z += TRAVEL_MAX_STEP;
        maxs.z -= 10.0;
    }
    finish = origin.add(direction.scale(3.0));
    hit = collision.for_body(collision.eye_height, 0.0, mins, maxs).trace(origin, finish);
    if hit.start_solid {
        return;
    }
    reached = origin.lerp(finish, hit.fraction);
    for body in bodies {
        if bodies_overlap(reached, body) and not bodies_overlap(origin, body) {
            result.blocked = True;
            result.block_model = 0;
            return;
        }
    }
    if hit.fraction < 1.0 and hit.model > 0 {
        result.blocked = True;
        result.block_model = hit.model;
    }
}

impl gap_distance(
    collision: CollisionMap, origin: Vec3, direction: Vec3, liquids: LiquidProbe | None = None
) -> float {
    box = collision.for_body(
        collision.eye_height, 0.0, Vec3(x=-15.0, y=-15.0, z=-24.0), Vec3(x=15.0, y=15.0, z=8.0)
    );
    under = box.trace(origin, origin.sub(Vec3(z=60.0)));
    if under.fraction >= 1.0 {
        return 1.0;
    }
    level = under.end.z + 1.0;
    dist = 8.0;
    while dist <= 100.0 {
        start = Vec3(
            x=origin.x + direction.x * dist, y=origin.y + direction.y * dist, z=level + 24.0
        );
        drop = box.trace(start, start.sub(Vec3(z=48.0 + TRAVEL_MAX_BARRIER)));
        if not drop.start_solid {
            if drop.end.z < level - TRAVEL_MAX_STEP - 8.0 {
                if liquids is not None and liquids.kind_at(drop.end.sub(Vec3(z=20.0))) == 1 {
                    return 0.0;
                }
                return dist;
            }
            level = drop.end.z;
        }
        dist += 8.0;
    }
    return 0.0;
}

impl predict_jump(
    collision: CollisionMap,
    origin: Vec3,
    velocity: Vec3,
    direction: Vec3,
    liquids: LiquidProbe | None = None,
) -> JumpLanding {
    point = origin.add(Vec3(z=0.75));
    step = velocity.scale(0.1);
    grounded = True;
    for n in range(30) {
        step.z -= _travel.gravity * 0.01;
        if n == 0 {
            speed = math.sqrt(step.x * step.x + step.y * step.y) * 10.0;
            if speed > 0.0 {
                keep = max(0.0, speed - 0.1 * max(speed, 100.0) * 6.0) / speed;
                step.x *= keep;
                step.y *= keep;
            }
            step.z = TRAVEL_JUMP_SPEED * 0.1 - _travel.gravity * 0.01 + 5.0;
            add = 320.0 - (step.x * direction.x + step.y * direction.y) * 10.0;
            if add > 0.0 {
                gain = min(32.0, add) * 0.1;
                step.x += direction.x * gain;
                step.y += direction.y * gain;
            }
        }
        left = step.add(Vec3());
        tries = 0;
        while True {
            target = point.add(left);
            hit = collision.trace(point, target);
            if hit.start_solid {
                return JumpLanding(point=point);
            }
            point = hit.end;
            if hit.fraction >= 1.0 {
                break;
            }
            stepped = False;
            if hit.normal.z == 0.0 and n > 2 {
                foot = point.sub(hit.normal.scale(0.25));
                rise = collision.trace(foot.add(Vec3(z=19.0)), foot);
                if not rise.start_solid and rise.fraction < 1.0 and rise.normal.z > 0.7 {
                    left = Vec3(x=target.x - rise.end.x, y=target.y - rise.end.y);
                    step.z = 0.0;
                    point = Vec3(x=point.x, y=point.y, z=rise.end.z);
                    stepped = True;
                }
            }
            if not stepped {
                before = step.z;
                left = left.sub(hit.normal.scale(left.dot(hit.normal)));
                step = step.sub(hit.normal.scale(step.dot(hit.normal)));
                if hit.normal.z > 0.7 {
                    grounded = True;
                }
                delta = 0.0;
                if before < 0.0 and step.z > before and not grounded {
                    delta = before;
                } elif grounded {
                    delta = step.z - before;
                }
                if delta * delta * 0.01 > 40.0 {
                    return JumpLanding(point=point, velocity=step.scale(10.0), frames=n, hurt=True);
                }
            }
            tries += 1;
            if tries > 20 {
                return JumpLanding(point=point);
            }
        }
        if step.z <= 10.0 and liquids is not None {
            kind = liquids.kind_at(point.sub(Vec3(z=22.0)));
            if kind != 0 {
                return JumpLanding(point=point, velocity=step.scale(10.0), frames=n, liquid=kind);
            }
        }
        floor = collision.trace(point, point.sub(Vec3(z=10.0)));
        grounded = not floor.start_solid and floor.fraction < 1.0 and floor.normal.z >= 0.7;
        if grounded {
            return JumpLanding(point=point, velocity=step.scale(10.0), frames=n, ground=True);
        }
    }
    return JumpLanding(point=point);
}

impl goal_area_speed(distance: float) -> float {
    speed = 4.0 * min(distance, 100.0);
    return 0.0 if speed < 10.0 else speed;
}

impl travel_swim(origin: Vec3, point: Vec3) -> TravelResult {
    direction = point.sub(origin).normalized();
    return TravelResult(
        direction=direction,
        speed=400.0,
        view_set=True,
        yaw=yaw_of(direction),
        pitch=pitch_of(direction),
    );
}

impl view_forward(yaw: float, pitch: float) -> Vec3 {
    level = math.cos(math.radians(pitch));
    return Vec3(
        x=math.cos(math.radians(yaw)) * level,
        y=math.sin(math.radians(yaw)) * level,
        z=-math.sin(math.radians(pitch)),
    );
}

impl travel_water_jump(
    origin: Vec3, passage: Passage, roll: float = 0.0, view: Vec3 | None = None
) -> TravelResult {
    look = passage.finish.sub(origin).add(Vec3(z=15.0 + roll * 40.0));
    forward = view if view is not None else look.normalized();
    direction = forward;
    if flat_toward(origin, passage.finish)[1] < 40.0 {
        direction = forward.add(Vec3(z=1.0)).normalized();
    }
    return TravelResult(
        direction=direction, speed=400.0, view_set=True, yaw=yaw_of(look), pitch=pitch_of(look)
    );
}

impl finish_water_jump(
    origin: Vec3, passage: Passage, wet: bool, rolls: list[float]
) -> TravelResult {
    if not wet {
        return TravelResult(speed=0.0);
    }
    aim = passage.finish.sub(origin).add(
        Vec3(x=rolls[0] * 10.0, y=rolls[1] * 10.0, z=70.0 + rolls[2] * 10.0)
    );
    direction = aim.normalized();
    return TravelResult(
        direction=direction,
        speed=400.0,
        view_set=True,
        yaw=yaw_of(direction),
        pitch=pitch_of(direction),
    );
}

impl air_control(origin: Vec3, velocity: Vec3, goal: Vec3) -> TravelResult | None {
    point = origin.add(Vec3());
    step = velocity.scale(0.1);
    for i in range(50) {
        step.z -= _travel.gravity * 0.01;
        if step.z < 0.0 and point.z + step.z < goal.z {
            point = point.add(step.scale((goal.z - point.z) / step.z));
            gap = goal.sub(point);
            distance = gap.length();
            direction = gap.scale(1.0 / distance) if distance > 0.000001 else Vec3();
            return TravelResult(
                direction=direction, speed=13.0 * min(distance, 32.0), air_control=True
            );
        }
        point = point.add(step);
    }
    return None;
}

impl fall_speed(start: Vec3, finish: Vec3) -> float | None {
    drop = start.z - finish.z;
    if drop < 0.0 {
        return None;
    }
    falling = math.sqrt(drop / (0.5 * _travel.gravity));
    if falling == 0.0 {
        return None;
    }
    speed = flat_toward(start, finish)[1] / falling;
    return speed if speed <= 320.0 else None;
}

impl travel_walk_off_ledge(origin: Vec3, passage: Passage) -> TravelResult {
    across = flat_toward(passage.start, passage.finish)[1];
    to_start = flat_toward(origin, passage.start);
    if to_start[1] < 48.0 {
        carried = fall_speed(passage.start, passage.finish);
        speed = 100.0 if across < 20.0 else (carried if carried is not None else 400.0);
        return TravelResult(direction=flat_toward(origin, passage.finish)[0], speed=speed);
    }
    speed = 400.0 - (256.0 - 4.0 * min(to_start[1], 64.0)) if across < 20.0 else 400.0;
    return TravelResult(direction=to_start[0], speed=speed);
}

impl finish_walk_off_ledge(origin: Vec3, velocity: Vec3, passage: Passage) -> TravelResult {
    toward = flat_toward(origin, passage.finish);
    landing = passage.finish.add(toward[0].scale(16.0)) if toward[1] > 16.0 else passage.finish;
    steer = air_control(origin, velocity, landing);
    if steer is not None {
        return steer;
    }
    return TravelResult(direction=toward[0], speed=400.0, air_control=True);
}

impl finish_jump_pad(origin: Vec3, velocity: Vec3, passage: Passage) -> TravelResult {
    steer = air_control(origin, velocity, passage.finish);
    if steer is not None {
        return steer;
    }
    return TravelResult(
        direction=flat_toward(origin, passage.finish)[0], speed=400.0, air_control=True
    );
}

impl approach_jump_pad(origin: Vec3, velocity: Vec3, passage: Passage) -> TravelResult {
    steer = air_control(origin, velocity, passage.start);
    if steer is not None {
        return steer;
    }
    return TravelResult(
        direction=flat_toward(origin, passage.start)[0], speed=400.0, air_control=True
    );
}

impl came_through(mesh: NavMesh, origin: Vec3, velocity: Vec3, area: int) -> bool {
    for i in range(17) {
        if mesh.aas.area_at(origin.sub(velocity.scale(0.2 * float(i) / 16.0))) == area {
            return True;
        }
    }
    return False;
}

impl mover_box(mesh: NavMesh, collision: CollisionMap, model: int) -> AABB | None {
    if model not in mesh.mover_bounds {
        return None;
    }
    for i in range(len(collision.models)) {
        if collision.models[i] == model {
            bounds = mesh.mover_bounds[model];
            offset = collision.offsets[i];
            return AABB(mins=bounds.mins.add(offset), maxs=bounds.maxs.add(offset));
        }
    }
    return None;
}

impl on_mover(collision: CollisionMap, box: AABB, model: int, origin: Vec3) -> bool {
    if origin.x > box.maxs.x + 16.0
        or origin.x < box.mins.x - 16.0
        or origin.y > box.maxs.y + 16.0
        or origin.y < box.mins.y - 16.0
    {
        return False;
    }
    floor = collision.trace(origin, origin.sub(Vec3(z=48.0)));
    return not floor.start_solid and floor.fraction < 1.0 and floor.model == model;
}

impl mover_bottom_center(box: AABB, passage: Passage) -> Vec3 {
    return Vec3(
        x=(box.mins.x + box.maxs.x) * 0.5, y=(box.mins.y + box.maxs.y) * 0.5, z=passage.start.z
    );
}

impl bob_position(box: AABB, axis: int) -> float {
    if axis == 0 {
        return (box.mins.x + box.maxs.x) * 0.5;
    }
    if axis == 1 {
        return (box.mins.y + box.maxs.y) * 0.5;
    }
    return (box.mins.z + box.maxs.z) * 0.5;
}

impl approach(origin: Vec3, point: Vec3, rate: float, cap: float) -> TravelResult {
    toward = flat_toward(origin, point);
    return TravelResult(direction=toward[0], speed=rate * min(toward[1], cap));
}

impl travel_weapon_jump(
    origin: Vec3, passage: Passage, view_yaw: float, view_pitch: float, weapon: str
) -> TravelResult {
    toward = flat_toward(origin, passage.start);
    result = TravelResult(weapon=weapon, view_set=True, pitch=90.0);
    result.yaw = yaw_of(toward[0]) if toward[1] > 0.000001 else view_yaw;
    if toward[1] < 5.0
        and abs(angle_gap(result.pitch, view_pitch)) < 5.0
        and abs(angle_gap(result.yaw, view_yaw)) < 5.0
    {
        run = flat_toward(origin, passage.finish);
        result.direction = run[0];
        result.speed = 800.0;
        result.jump = True;
        result.attack = True;
        result.yaw = yaw_of(run[0]) if run[1] > 0.000001 else result.yaw;
        return result;
    }
    result.direction = toward[0];
    result.speed = 5.0 * min(toward[1], 80.0);
    return result;
}

impl finish_weapon_jump(origin: Vec3, velocity: Vec3, passage: Passage) -> TravelResult {
    steer = air_control(origin, velocity, passage.finish);
    if steer is not None {
        return steer;
    }
    toward = flat_toward(origin, passage.finish);
    return TravelResult(direction=toward[0], speed=400.0, air_control=True);
}

impl travel_ladder(origin: Vec3, passage: Passage) -> TravelResult {
    gap = passage.finish.sub(origin);
    direction = gap.normalized();
    look = Vec3(x=direction.x, y=direction.y, z=3.0 * direction.z);
    flat = math.sqrt(look.x * look.x + look.y * look.y);
    return TravelResult(
        direction=direction,
        speed=400.0,
        view_set=True,
        yaw=yaw_of(look),
        pitch=-math.degrees(math.atan2(look.z, flat)),
    );
}

impl compass(count: int) -> list[Vec3] {
    return [
        Vec3(
            x=math.cos(float(k) * 2.0 * math.pi / float(count)),
            y=math.sin(float(k) * 2.0 * math.pi / float(count)),
        )
        for k in range(count)
    ];
}

impl over_footprint(origin: Vec3, lo: Vec3, hi: Vec3) -> bool {
    return origin.x > lo.x and origin.x < hi.x and origin.y > lo.y and origin.y < hi.y;
}

impl soonest_out(
    collision: CollisionMap, origin: Vec3, lo: Vec3, hi: Vec3, ways: list[Vec3], cap: float
) -> Vec3 | None {
    best: Vec3 | None = None;
    best_score = 1.0e9;
    for way in ways {
        out = 1.0e9;
        if way.x > 0.001 {
            out = min(out, (hi.x - origin.x) / way.x);
        } elif way.x < -0.001 {
            out = min(out, (lo.x - origin.x) / way.x);
        }
        if way.y > 0.001 {
            out = min(out, (hi.y - origin.y) / way.y);
        } elif way.y < -0.001 {
            out = min(out, (lo.y - origin.y) / way.y);
        }
        reach = min(out, cap) + 8.0;
        room = collision.trace(origin, origin.add(way.scale(reach))).fraction * reach;
        score = out if room >= out else 10000.0 - room;
        if score < best_score {
            best_score = score;
            best = way;
        }
    }
    return best;
}

impl out_of_footprint(
    origin: Vec3, box: AABB, passage: Passage, collision: CollisionMap | None
) -> Vec3 {
    away = flat_toward(mover_bottom_center(box, passage), origin)[0];
    if collision is None {
        return away;
    }
    way = soonest_out(
        collision,
        origin,
        box.mins.sub(BODY_REACH_BELOW),
        box.maxs.add(BODY_REACH_ABOVE),
        compass(8),
        300.0,
    );
    return way if way is not None else away;
}

impl board_mover(
    origin: Vec3, passage: Passage, box: AABB, ready: bool, collision: CollisionMap | None = None
) -> TravelResult {
    near_end = passage.finish.sub(origin);
    if near_end.length() < 64.0 {
        return TravelResult(
            direction=near_end.normalized(), speed=6.0 * min(near_end.length(), 60.0)
        );
    }
    to_start = flat_toward(origin, passage.start);
    if not ready {
        if over_footprint(origin, box.mins.sub(BODY_REACH_BELOW), box.maxs.add(BODY_REACH_ABOVE)) {
            return TravelResult(
                direction=out_of_footprint(origin, box, passage, collision),
                speed=200.0,
                waiting=True,
            );
        }
        margin = Vec3(x=24.0, y=24.0);
        if over_footprint(origin, box.mins.sub(margin), box.maxs.add(margin)) {
            return TravelResult(speed=0.0, waiting=True);
        }
        result = TravelResult(
            direction=to_start[0], speed=6.0 * min(to_start[1], 60.0), waiting=True
        );
        if result.speed <= 5.0 {
            result.direction = Vec3();
            result.speed = 0.0;
        }
        return result;
    }
    to_center = flat_toward(origin, mover_bottom_center(box, passage));
    if to_start[1] < 20.0 or to_center[1] < to_start[1] or to_start[0].dot(to_center[0]) < 0.0 {
        return TravelResult(direction=to_center[0], speed=6.0 * min(to_center[1], 60.0));
    }
    return TravelResult(direction=to_start[0], speed=6.0 * min(to_start[1], 60.0));
}

impl ride_mover(origin: Vec3, passage: Passage, box: AABB, arrived: bool) -> TravelResult {
    if arrived {
        toward = flat_toward(origin, passage.finish);
        return TravelResult(direction=toward[0], speed=400.0);
    }
    to_center = flat_toward(origin, mover_bottom_center(box, passage));
    if to_center[1] > 10.0 {
        return TravelResult(direction=to_center[0], speed=4.0 * min(to_center[1], 100.0));
    }
    return TravelResult(speed=0.0, waiting=True);
}

impl travel_elevator(
    mesh: NavMesh, collision: CollisionMap, origin: Vec3, grounded: bool, passage: Passage
) -> TravelResult {
    box = mover_box(mesh, collision, passage.model);
    if box is None {
        return TravelResult(failure=True);
    }
    if not grounded {
        bottom = mover_bottom_center(box, passage).sub(origin);
        top = passage.finish.sub(origin);
        aim = bottom if abs(bottom.z) < abs(top.z) else top;
        return TravelResult(direction=aim.normalized(), speed=300.0);
    }
    if on_mover(collision, box, passage.model, origin) {
        return ride_mover(
            origin, passage, box, abs(origin.z - passage.finish.z) < TRAVEL_MAX_BARRIER
        );
    }
    return board_mover(origin, passage, box, box.maxs.z < passage.start.z, collision);
}

impl travel_funcbob(
    mesh: NavMesh, collision: CollisionMap, origin: Vec3, grounded: bool, passage: Passage
) -> TravelResult {
    box = mover_box(mesh, collision, passage.model);
    if box is None {
        return TravelResult(failure=True);
    }
    where = bob_position(box, passage.axis);
    if not grounded {
        if abs(where - passage.far) < 16.0 {
            toward = flat_toward(origin, passage.finish);
            return TravelResult(direction=toward[0], speed=6.0 * min(toward[1], 60.0));
        }
        to_center = flat_toward(origin, mover_bottom_center(box, passage));
        if to_center[1] > 5.0 {
            return TravelResult(direction=to_center[0], speed=4.0 * min(to_center[1], 100.0));
        }
        return TravelResult(speed=0.0);
    }
    if on_mover(collision, box, passage.model, origin) {
        return ride_mover(origin, passage, box, abs(where - passage.far) < 24.0);
    }
    return board_mover(origin, passage, box, abs(where - passage.near) <= 16.0, collision);
}

impl FollowRoute.on_obstacle(origin: Vec3, standing: int) -> bool {
    floor = self.collision.trace(origin, origin.sub(Vec3(z=3.0)));
    if not floor.start_solid and floor.fraction < 1.0 and floor.model > 0 {
        if floor.model in self.mesh.mover_bounds
            or (standing > 0 and self.mesh.aas.areas[standing].reach_count > 0)
        {
            return False;
        }
        self.result = TravelResult(speed=0.0, blocked=True, block_model=floor.model, on_top=True);
        return True;
    }
    for body in self.bodies {
        rise = origin.z - body.z;
        if abs(origin.x - body.x) < 30.0
            and abs(origin.y - body.y) < 30.0
            and rise >= 56.0
            and rise <= 59.0
        {
            self.result = TravelResult(speed=0.0, blocked=True, on_top=True);
            return True;
        }
    }
    return False;
}

impl FollowRoute.ducks(origin: Vec3) -> bool {
    route = self.route;
    passage = route.passages[0] if route.passages else None;
    if passage is not None {
        if passage.kind == TRAVEL_CROUCH {
            return True;
        }
        if passage.kind == TRAVEL_WALK
            and self.mesh.aas.areas[passage.target].presence & PRESENCE_NORMAL == 0
            and min(flat_toward(origin, passage.start)[1], flat_toward(origin, passage.finish)[1])
                < 20.0
        {
            return True;
        }
    }
    return self.ducked
        and self.collision.for_body(self.eye_height, 0.0).trace(origin, origin).start_solid;
}

impl FollowRoute.heading(move: TravelResult, origin: Vec3, standing: int) {
    self.result = move;
    move.crouch = move.crouch or self.ducks(origin);
    check_blocked(self.collision, origin, move.direction, self.bodies, move);
    if not move.blocked and (standing == 0 or self.mesh.aas.areas[standing].reach_count == 0) {
        floor = self.collision.trace(origin, origin.sub(Vec3(z=3.0)));
        if not floor.start_solid and floor.fraction < 1.0 and floor.model > 0 {
            move.blocked = True;
            move.block_model = floor.model;
            move.on_top = True;
        }
    }
    if move.blocked {
        self.route.leg_started -= 10.0 * self.dt;
    }
}

impl FollowRoute.crandom -> float {
    dice = self.dice;
    return dice.random() * 2.0 - 1.0 if dice is not None else 0.0;
}

impl FollowRoute.at_takeoff -> bool {
    route = self.route;
    passage = route.passages[0] if route.passages else None;
    return passage is not None
        and passage.kind in [TRAVEL_JUMP, TRAVEL_BARRIERJUMP]
        and bool(route.launches)
        and route.launches[0].z > 0.0;
}

impl FollowRoute.jump_due(origin: Vec3) -> bool {
    if not self.at_takeoff() {
        return False;
    }
    route = self.route;
    passage = route.passages[0];
    reach = 9.0 if passage is not None and passage.kind == TRAVEL_BARRIERJUMP else 24.0;
    return flat_toward(origin, route.points[0])[1] < reach
        and abs(route.points[0].z - origin.z) < 28.0;
}

impl FollowRoute.travel with Player entry {
    route = self.route;
    origin = here.pos.sub(Vec3(z=self.eye_height));
    standing = self.mesh.locate(origin);
    if here.grounded {
        if self.on_obstacle(origin, standing) {
            return;
        }
        if standing == 0 {
            self.result = TravelResult(failure=True, blocked=True, in_solid=True);
            return;
        }
    }
    while route.points {
        passage = route.passages[0] if route.passages else None;
        if passage is not None
            and (special_travel(passage.kind) or passage.kind == TRAVEL_TELEPORT)
        {
            if standing != route.areas[0] {
                break;
            }
        } elif self.at_takeoff() {
            if not self.jump_due(origin) {
                break;
            }
        } elif not (
            waypoint_reached(route.points[0], origin, True)
            or (route.areas[0] > 0 and standing == route.areas[0])
        ) {
            break;
        }
        if route.launches and route.launches[0].z > 0.0 {
            if not here.grounded {
                break;
            }
            self.launch = route.launches[0];
            if passage is not None {
                self.launch = jump_launch(origin, passage.finish);
            }
        }
        route.advance(self.clock);
        if self.launch is not None {
            break;
        }
    }
    if not route.points {
        self.result = TravelResult(speed=0.0);
        return;
    }
    if route.leg_started < 0.0 {
        route.leg_started = self.clock;
    }
    passage = route.passages[0] if route.passages else None;
    kind = passage.kind if passage is not None else TRAVEL_WALK;
    avoid = self.avoid;
    if passage is not None and avoid is not None and not route.noted {
        route.noted = True;
        avoid.add(passage, self.clock);
    }
    if self.clock - route.leg_started > reachability_time(kind) {
        route.abandon();
        self.result = TravelResult(speed=0.0);
        return;
    }
    if passage is not None and passage.kind in [TRAVEL_ROCKETJUMP, TRAVEL_BFGJUMP] {
        weapon = "rocketlauncher" if passage.kind == TRAVEL_ROCKETJUMP else "bfg";
        if here.grounded {
            self.result = travel_weapon_jump(
                origin, passage, self.view_yaw, self.view_pitch, weapon
            );
            if self.result.jump {
                route.jumped = True;
            }
        } elif route.jumped {
            self.result = finish_weapon_jump(origin, here.velocity, passage);
        } else {
            self.result = TravelResult(speed=0.0);
        }
        return;
    }
    if passage is not None and passage.kind == TRAVEL_LADDER {
        self.result = travel_ladder(origin, passage);
        return;
    }
    if passage is not None and passage.kind == TRAVEL_WATERJUMP {
        if here.grounded or here.water_depth >= 2 {
            self.result = travel_water_jump(
                origin, passage, self.crandom(), view_forward(self.view_yaw, self.view_pitch)
            );
        } else {
            self.result = finish_water_jump(
                origin,
                passage,
                here.water_depth >= 1,
                [self.crandom(), self.crandom(), self.crandom()],
            );
        }
        return;
    }
    if passage is not None and passage.kind in [TRAVEL_ELEVATOR, TRAVEL_FUNCBOB] {
        if passage.kind == TRAVEL_ELEVATOR {
            self.result = travel_elevator(
                self.mesh, self.collision, origin, here.grounded, passage
            );
        } else {
            self.result = travel_funcbob(self.mesh, self.collision, origin, here.grounded, passage);
        }
        box = mover_box(self.mesh, self.collision, passage.model);
        if box is not None and on_mover(self.collision, box, passage.model, origin) {
            route.leg_started = max(
                route.leg_started, self.clock - reachability_time(passage.kind) + 5.0
            );
        }
        return;
    }
    if here.water_depth >= 2 {
        swim = travel_swim(origin, route.points[0]);
        if passage is None {
            swim.speed = goal_area_speed(route.points[0].sub(origin).length());
        }
        self.heading(swim, origin, standing);
        return;
    }
    if passage is not None and passage.kind == TRAVEL_JUMPPAD {
        if here.grounded {
            if route.jumped and standing != passage.source {
                route.abandon();
                self.result = TravelResult(speed=0.0);
                return;
            }
            self.heading(
                TravelResult(direction=flat_toward(origin, passage.start)[0], speed=400.0),
                origin,
                standing,
            );
            return;
        }
        if not route.jumped and came_through(self.mesh, origin, here.velocity, passage.source) {
            route.jumped = True;
        }
        if route.jumped {
            self.heading(finish_jump_pad(origin, here.velocity, passage), origin, standing);
        } else {
            self.heading(approach_jump_pad(origin, here.velocity, passage), origin, standing);
        }
        return;
    }
    if passage is not None and passage.kind == TRAVEL_WALKOFFLEDGE {
        if here.grounded {
            self.heading(travel_walk_off_ledge(origin, passage), origin, standing);
        } else {
            self.heading(finish_walk_off_ledge(origin, here.velocity, passage), origin, standing);
        }
        return;
    }
    aim = route.points[0];
    if passage is not None
        and passage.kind == TRAVEL_WALK
        and route.areas[0] == passage.target
        and not route.begun
    {
        if flat_toward(origin, passage.start)[1] < 10.0 {
            route.begun = True;
        } else {
            aim = passage.start;
        }
    }
    toward = flat_toward(origin, aim);
    speed = 400.0;
    if passage is None {
        speed = goal_area_speed(toward[1]);
    } elif passage.kind == TRAVEL_TELEPORT and toward[1] < 30.0 {
        speed = 200.0;
    } elif passage.kind == TRAVEL_WALK and here.grounded {
        if self.clock - route.gap_checked >= 0.1 {
            route.gap_checked = self.clock;
            route.gap = gap_distance(self.collision, origin, toward[0], self.liquids);
        }
        if route.gap > 0.0 {
            speed = 400.0 - (360.0 - 2.0 * route.gap);
        }
    } elif passage.kind == TRAVEL_BARRIERJUMP and self.at_takeoff() {
        speed = 6.0 * min(toward[1], 60.0);
    }
    self.heading(TravelResult(direction=toward[0], speed=speed), origin, standing);
}
