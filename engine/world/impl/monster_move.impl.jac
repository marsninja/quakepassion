impl anglemod(angle: float) -> float {
    turned = angle - 360.0 * math.floor(angle / 360.0);
    return 0.0 if turned >= 360.0 else turned;
}

impl vectoyaw(direction: Vec3) -> float {
    if direction.x == 0.0 and direction.y == 0.0 {
        return 0.0;
    }
    yaw = float(int(math.atan2(direction.y, direction.x) * 180.0 / math.pi));
    return yaw + 360.0 if yaw < 0.0 else yaw;
}

impl MonsterBody.standing -> Vec3 {
    if self.stride_time <= 0.0 {
        return self.pos;
    }
    if not self.shifted() {
        return self.stride_to;
    }
    return self.pos.add(self.stride_to.sub(self.stride_at));
}

impl MonsterBody.shifted -> bool {
    return self.pos.x != self.stride_at.x
        or self.pos.y != self.stride_at.y
        or self.pos.z != self.stride_at.z;
}

impl MonsterBody.facing -> float {
    if self.yaw == self.turn_at {
        return self.turn_to;
    }
    return anglemod(math.degrees(self.yaw));
}

impl MonsterBody.settle {
    if self.stride_time > 0.0 {
        self.pos = self.standing();
        self.stride_time = 0.0;
    }
    if self.yaw == self.turn_at {
        self.yaw = math.radians(self.turn_to);
    } else {
        self.turn_to = anglemod(math.degrees(self.yaw));
    }
    self.turn_at = self.yaw;
}

impl MonsterBody.stride(start: Vec3, seconds: float) {
    self.stride_to = self.pos;
    still = start.x == self.pos.x and start.y == self.pos.y and start.z == self.pos.z;
    if seconds <= 0.0 or (still and self.yaw == math.radians(self.turn_to)) {
        self.stride_time = 0.0;
        self.yaw = math.radians(self.turn_to);
        self.turn_at = self.yaw;
        return;
    }
    self.pos = start;
    self.stride_at = Vec3(x=start.x, y=start.y, z=start.z);
    self.stride_time = seconds;
}

impl MonsterBody.advance(dt: float) {
    if self.stride_time <= 0.0 or dt <= 0.0 {
        return;
    }
    left = self.stride_time - dt;
    if left <= 0.000001 {
        self.pos = self.standing();
        self.stride_time = 0.0;
        if self.yaw == self.turn_at {
            self.yaw = math.radians(self.turn_to);
            self.turn_at = self.yaw;
        }
        return;
    }
    if self.shifted() {
        self.stride_to = self.standing();
    }
    share = dt / self.stride_time;
    self.pos = self.pos.add(self.stride_to.sub(self.pos).scale(share));
    self.stride_at = Vec3(x=self.pos.x, y=self.pos.y, z=self.pos.z);
    self.stride_time = left;
    if self.yaw == self.turn_at {
        turn = math.radians(self.turn_to) - self.yaw;
        turn = math.atan2(math.sin(turn), math.cos(turn));
        self.yaw += turn * share;
        self.turn_at = self.yaw;
    }
}

impl MonsterBody.solid_box -> AABB {
    origin = self.standing();
    rule = self.rule;
    return AABB(
        mins=Vec3(
            x=origin.x - rule.width,
            y=origin.y - rule.width,
            z=origin.z - self.eye_height + rule.hull_bottom,
        ),
        maxs=Vec3(
            x=origin.x + rule.width,
            y=origin.y + rule.width,
            z=origin.z - self.eye_height + rule.hull_top,
        ),
    );
}

impl step_rand(body: MonsterBody, sides: int) -> int {
    if body.step_random <= 0 {
        body.step_random = 1;
    }
    body.step_random = (body.step_random * 48271) % 2147483647;
    return min(sides - 1, int(float(body.step_random) / 2147483647.0 * float(sides)));
}

impl sweep_entry(start: Vec3, finish: Vec3, mins: Vec3, maxs: Vec3, solid: AABB) -> float {
    lows = [solid.mins.x - maxs.x, solid.mins.y - maxs.y, solid.mins.z - maxs.z];
    highs = [solid.maxs.x - mins.x, solid.maxs.y - mins.y, solid.maxs.z - mins.z];
    starts = [start.x, start.y, start.z];
    deltas = [finish.x - start.x, finish.y - start.y, finish.z - start.z];
    if starts[0] > lows[0]
        and starts[0] < highs[0]
        and starts[1] > lows[1]
        and starts[1] < highs[1]
        and starts[2] > lows[2]
        and starts[2] < highs[2]
    {
        return 1.0;
    }
    enter = 0.0;
    leave = 1.0;
    for axis in range(3) {
        if abs(deltas[axis]) < 0.000001 {
            if starts[axis] <= lows[axis] or starts[axis] >= highs[axis] {
                return 1.0;
            }
            continue;
        }
        a = (lows[axis] - starts[axis]) / deltas[axis];
        b = (highs[axis] - starts[axis]) / deltas[axis];
        enter = max(enter, min(a, b));
        leave = min(leave, max(a, b));
        if enter >= leave {
            return 1.0;
        }
    }
    return enter;
}

impl sweep_normal(start: Vec3, finish: Vec3, mins: Vec3, maxs: Vec3, solid: AABB) -> Vec3 {
    if sweep_entry(start, finish, mins, maxs, solid) >= 1.0 {
        return Vec3();
    }
    lows = [solid.mins.x - maxs.x, solid.mins.y - maxs.y, solid.mins.z - maxs.z];
    highs = [solid.maxs.x - mins.x, solid.maxs.y - mins.y, solid.maxs.z - mins.z];
    starts = [start.x, start.y, start.z];
    deltas = [finish.x - start.x, finish.y - start.y, finish.z - start.z];
    face = -1;
    latest = -1.0e30;
    for axis in range(3) {
        if abs(deltas[axis]) < 0.000001 {
            continue;
        }
        reached = min(
            (lows[axis] - starts[axis]) / deltas[axis], (highs[axis] - starts[axis]) / deltas[axis]
        );
        if reached > latest {
            latest = reached;
            face = axis;
        }
    }
    if face < 0 {
        return Vec3();
    }
    back = -1.0 if deltas[face] > 0.0 else 1.0;
    return Vec3(
        x=back if face == 0 else 0.0, y=back if face == 1 else 0.0, z=back if face == 2 else 0.0
    );
}

impl touching_face(point: Vec3, normal: Vec3, mins: Vec3, maxs: Vec3, solid: AABB) -> Vec3 {
    spot = point.add(Vec3());
    if normal.x < 0.0 {
        spot.x = solid.mins.x - maxs.x;
    } elif normal.x > 0.0 {
        spot.x = solid.maxs.x - mins.x;
    } elif normal.y < 0.0 {
        spot.y = solid.mins.y - maxs.y;
    } elif normal.y > 0.0 {
        spot.y = solid.maxs.y - mins.y;
    } elif normal.z < 0.0 {
        spot.z = solid.mins.z - maxs.z;
    } elif normal.z > 0.0 {
        spot.z = solid.maxs.z - mins.z;
    }
    return spot;
}

impl drop_trace(space: StepSpace, body: MonsterBody, start: Vec3, finish: Vec3) -> Trace {
    trace = space.collision.trace(start, finish, escape=True);
    rule = body.rule;
    for solid in space.solids {
        if start.x + rule.width <= solid.mins.x
            or start.x - rule.width >= solid.maxs.x
            or start.y + rule.width <= solid.mins.y
            or start.y - rule.width >= solid.maxs.y
        {
            continue;
        }
        if start.z + rule.hull_bottom < solid.maxs.z and start.z + rule.hull_top > solid.mins.z {
            trace.start_solid = True;
            if finish.z + rule.hull_top > solid.mins.z {
                trace.all_solid = True;
            }
            continue;
        }
        rest = solid.maxs.z - rule.hull_bottom + 0.03125;
        if start.z >= rest and rest > finish.z {
            fraction = (start.z - rest) / (start.z - finish.z);
            if fraction < trace.fraction {
                trace.fraction = fraction;
                trace.normal = Vec3(z=1.0);
                trace.end = Vec3(x=start.x, y=start.y, z=rest);
            }
        }
    }
    return trace;
}

impl feet_wet(space: StepSpace, origin: Vec3) -> bool {
    liquids = space.liquids;
    if liquids is None {
        return False;
    }
    return liquids.kind_at(origin.add(Vec3(z=space.mins.z + 1.0))) > 0;
}

impl check_bottom(space: StepSpace, body: MonsterBody) -> bool {
    view = space.collision;
    origin = body.pos.sub(Vec3(z=body.eye_height));
    mins = origin.add(space.mins);
    maxs = origin.add(space.maxs);
    easy = True;
    for x in [mins.x, maxs.x] {
        for y in [mins.y, maxs.y] {
            corner = Vec3(x=x, y=y, z=mins.z - 1.0);
            if easy and not view.trace_point(corner, corner).start_solid {
                easy = False;
            }
        }
    }
    if easy {
        return True;
    }
    start = Vec3(x=(mins.x + maxs.x) * 0.5, y=(mins.y + maxs.y) * 0.5, z=mins.z);
    stop = start.sub(Vec3(z=2.0 * STEPSIZE));
    middle = view.trace(start, stop, point=True, escape=True);
    if middle.fraction == 1.0 {
        return False;
    }
    for x in [mins.x, maxs.x] {
        for y in [mins.y, maxs.y] {
            under = view.trace(
                Vec3(x=x, y=y, z=start.z), Vec3(x=x, y=y, z=stop.z), point=True, escape=True
            );
            if under.fraction == 1.0 or middle.end.z - under.end.z > STEPSIZE + 0.001 {
                return False;
            }
        }
    }
    return True;
}

impl movestep(space: StepSpace, body: MonsterBody, move: Vec3) -> bool {
    lift = Vec3(z=body.eye_height);
    oldorg = body.pos.sub(lift);
    view = space.collision;
    rule = body.rule;
    quake2 = space.game == "q2";
    box_mins = Vec3(x=-rule.width, y=-rule.width, z=rule.hull_bottom);
    box_maxs = Vec3(x=rule.width, y=rule.width, z=rule.hull_top);
    if rule.movement == "fly" or rule.movement == "swim" {
        swims = rule.movement == "swim";
        for attempt in range(2) {
            neworg = oldorg.add(move);
            if attempt == 0 and space.chasing {
                dz = oldorg.z - space.seek_z;
                if not quake2 or space.seek_client {
                    if dz > 40.0 {
                        neworg.z -= 8.0;
                    }
                    if dz < 30.0 and not (quake2 and swims and space.water_level < 2) {
                        neworg.z += 8.0;
                    }
                } elif dz > 8.0 {
                    neworg.z -= 8.0;
                } elif dz > 0.0 {
                    neworg.z -= dz;
                } elif dz < -8.0 {
                    neworg.z += 8.0;
                } else {
                    neworg.z += dz;
                }
            }
            trace = view.trace(oldorg, neworg, escape=True);
            blocked = trace.fraction < 1.0;
            for solid in space.solids {
                if not blocked and sweep_entry(oldorg, neworg, box_mins, box_maxs, solid) < 1.0 {
                    blocked = True;
                }
            }
            if quake2 and space.liquids is not None {
                if not swims and space.water_level == 0 and feet_wet(space, trace.end) {
                    return False;
                }
                if swims and space.water_level < 2 and not feet_wet(space, trace.end) {
                    return False;
                }
            }
            if not blocked {
                liquids = space.liquids;
                if not quake2
                    and swims
                    and liquids is not None
                    and liquids.kind_at(trace.end) == 0
                {
                    return False;
                }
                body.pos = trace.end.add(lift);
                return True;
            }
            if not space.chasing {
                break;
            }
        }
        return False;
    }
    neworg = oldorg.add(move);
    neworg.z += STEPSIZE;
    end = neworg.sub(Vec3(z=2.0 * STEPSIZE));
    trace = drop_trace(space, body, neworg, end);
    if trace.all_solid {
        return False;
    }
    if trace.start_solid {
        neworg.z -= STEPSIZE;
        trace = drop_trace(space, body, neworg, end);
        if trace.all_solid or trace.start_solid {
            return False;
        }
    }
    if quake2 and space.water_level == 0 and feet_wet(space, trace.end) {
        return False;
    }
    if trace.fraction == 1.0 {
        if body.partial_ground {
            body.pos = body.pos.add(move);
            body.grounded = False;
            return True;
        }
        return False;
    }
    body.pos = trace.end.add(lift);
    if not check_bottom(space, body) {
        if body.partial_ground {
            return True;
        }
        body.pos = oldorg.add(lift);
        return False;
    }
    body.partial_ground = False;
    body.grounded = True;
    return True;
}

impl turn_ideal(body: MonsterBody) {
    current = anglemod(body.turn_to);
    ideal = body.ideal_yaw;
    if current == ideal {
        return;
    }
    move = ideal - current;
    speed = body.rule.yaw_speed;
    if ideal > current {
        if move >= 180.0 {
            move -= 360.0;
        }
    } elif move <= -180.0 {
        move += 360.0;
    }
    if move > 0.0 {
        move = min(move, speed);
    } else {
        move = max(move, -speed);
    }
    body.turn_to = anglemod(current + move);
}

impl step_direction(space: StepSpace, body: MonsterBody, yaw: float, dist: float) -> bool {
    body.ideal_yaw = yaw;
    turn_ideal(body);
    heading = math.radians(yaw);
    move = Vec3(x=math.cos(heading) * dist, y=math.sin(heading) * dist);
    before = body.pos;
    if movestep(space, body, move) {
        delta = body.turn_to - body.ideal_yaw;
        if delta > 45.0 and delta < 315.0 {
            body.pos = before;
        }
        return True;
    }
    return False;
}

impl new_chase_dir(space: StepSpace, body: MonsterBody, goal: Vec3, dist: float) {
    origin = body.pos.sub(Vec3(z=body.eye_height));
    olddir = anglemod(float(int(body.ideal_yaw / 45.0)) * 45.0);
    turnaround = anglemod(olddir - 180.0);
    deltax = goal.x - origin.x;
    deltay = goal.y - origin.y;
    first = NO_DIRECTION;
    if deltax > 10.0 {
        first = 0.0;
    } elif deltax < -10.0 {
        first = 180.0;
    }
    second = NO_DIRECTION;
    if deltay < -10.0 {
        second = 270.0;
    } elif deltay > 10.0 {
        second = 90.0;
    }
    if first != NO_DIRECTION and second != NO_DIRECTION {
        tdir = 0.0;
        if first == 0.0 {
            tdir = 45.0 if second == 90.0 else 315.0;
        } else {
            tdir = 135.0 if second == 90.0 else 215.0;
        }
        if tdir != turnaround and step_direction(space, body, tdir, dist) {
            return;
        }
    }
    if step_rand(body, 4) & 1 != 0 or abs(deltay) > abs(deltax) {
        swap = first;
        first = second;
        second = swap;
    }
    if first != NO_DIRECTION and first != turnaround and step_direction(space, body, first, dist) {
        return;
    }
    if second != NO_DIRECTION
        and second != turnaround
        and step_direction(space, body, second, dist)
    {
        return;
    }
    if step_direction(space, body, olddir, dist) {
        return;
    }
    headings = [0.0, 45.0, 90.0, 135.0, 180.0, 225.0, 270.0, 315.0];
    if step_rand(body, 2) == 0 {
        headings = [315.0, 270.0, 225.0, 180.0, 135.0, 90.0, 45.0, 0.0];
    }
    for tdir in headings {
        if tdir != turnaround and step_direction(space, body, tdir, dist) {
            return;
        }
    }
    if step_direction(space, body, turnaround, dist) {
        return;
    }
    body.ideal_yaw = olddir;
    if not check_bottom(space, body) {
        body.partial_ground = True;
    }
}

impl close_enough(body: MonsterBody, goal: AABB, dist: float) -> bool {
    box = body.solid_box();
    return goal.mins.x - 1.0 <= box.maxs.x + 1.0 + dist
        and goal.maxs.x + 1.0 >= box.mins.x - 1.0 - dist
        and goal.mins.y - 1.0 <= box.maxs.y + 1.0 + dist
        and goal.maxs.y + 1.0 >= box.mins.y - 1.0 - dist
        and goal.mins.z - 1.0 <= box.maxs.z + 1.0 + dist
        and goal.maxs.z + 1.0 >= box.mins.z - 1.0 - dist;
}

impl can_step(body: MonsterBody) -> bool {
    return body.grounded or body.rule.movement == "fly" or body.rule.movement == "swim";
}

impl WalkMove.walk with MonsterBody entry {
    if not can_step(here) {
        return;
    }
    heading = math.radians(self.yaw);
    self.moved = movestep(
        self.space, here, Vec3(x=math.cos(heading) * self.dist, y=math.sin(heading) * self.dist)
    );
}

impl SlideMove.sidestep(body: MonsterBody, yaw: float) -> bool {
    if not can_step(body) {
        return False;
    }
    heading = math.radians(yaw);
    return movestep(
        self.space, body, Vec3(x=math.cos(heading) * self.dist, y=math.sin(heading) * self.dist)
    );
}

impl SlideMove.strafe with MonsterBody entry {
    here.ideal_yaw = self.yaw;
    turn_ideal(here);
    offset = 90.0 if here.lefty else -90.0;
    if self.sidestep(here, here.ideal_yaw + offset) {
        return;
    }
    here.lefty = not here.lefty;
    self.sidestep(here, here.ideal_yaw - offset);
}

impl MoveToGoal.chase with MonsterBody entry {
    if not can_step(here) {
        return;
    }
    box = self.near;
    if box is not None and close_enough(here, box, self.dist) {
        return;
    }
    if step_rand(here, 4) == 1 or not step_direction(self.space, here, here.ideal_yaw, self.dist) {
        new_chase_dir(self.space, here, self.goal, self.dist);
    }
}
