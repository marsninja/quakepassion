impl unstick(collision: CollisionMap, origin: Vec3) -> Vec3 {
    if not collision.trace(origin, origin).start_solid {
        return origin;
    }
    for rise in range(18) {
        for dx in [0.0, -1.0, 1.0] {
            for dy in [0.0, -1.0, 1.0] {
                spot = origin.add(Vec3(x=dx, y=dy, z=float(rise)));
                if not collision.trace(spot, spot).start_solid {
                    return spot;
                }
            }
        }
    }
    return origin;
}

impl MovementProfile.command_speed(
    forward: float, side: float, up: float, vertical: bool, full: float, top: float
) -> float {
    if full <= 0.0 {
        return top;
    }
    moved = math.sqrt(forward * forward + side * side + (up * up if vertical else 0.0));
    if moved <= 0.0 {
        return 0.0;
    }
    if self.scaled_command {
        total = math.sqrt(forward * forward + side * side + up * up);
        largest = max(abs(forward), abs(side), abs(up));
        return top * min(1.0, largest) / total * moved;
    }
    return min(moved * full, top);
}

impl movement_profile(game: str) -> MovementProfile {
    if game == "q1" {
        return MovementProfile(
            friction=4.0,
            edge_friction=2.0,
            flat_friction=True,
            water_friction=4.0,
            friction_by_depth=False,
            wade_friction=False,
            air_accelerate=10.0,
            air_speed_cap=30.0,
            knockback_skid=False,
            stand_eye_height=22.0,
            swim_scale=0.7,
            swim_caps_wish=False,
            swim_accelerate=10.0,
            swim_adds_by_speed=True,
            swim_steps=True,
            swim_jump=True,
            jump_adds=True,
            wet_step=True,
            prefer_step=True,
            wall_friction=True,
            water_jump_low=8.0,
            water_jump_high=32.0,
            water_jump_reach=24.0,
            water_jump_lift=225.0,
            water_jump_into_wall=True,
            water_jump_holds=True,
        );
    }
    if game == "q2" {
        return MovementProfile(
            max_speed=300.0,
            knockback_skid=False,
            can_duck=True,
            duck_speed=100.0,
            duck_slows_air=True,
            duck_needs_ground=True,
            duck_top_drop=28.0,
            duck_eye_height=-2.0,
            stand_eye_height=22.0,
            swim_caps_wish=False,
            swim_accelerate=10.0,
            swim_steps=True,
            swim_jump=True,
            swim_jump_guarded=True,
            jump_adds=True,
            jump_at_least=True,
            jump_before_friction=True,
            land_hold=True,
            air_step=True,
            climbs_ladders=True,
            current_speed=400.0,
            conveyor_speed=100.0,
        );
    }
    if game == "q3" {
        return MovementProfile(
            flat_friction=True,
            can_duck=True,
            wade_slowdown=0.5,
            kickoff_speed=10.0,
            jump_before_friction=True,
            follow_ground=False,
            air_step=True,
            rise_needs_ground=True,
            water_jump_push=200.0,
            water_jump_pitched=True,
            scaled_command=True,
        );
    }
    return MovementProfile();
}

impl clip_velocity(velocity: Vec3, normal: Vec3) -> Vec3 {
    into = velocity.dot(normal);
    return velocity.sub(normal.scale(min(0.0, into)));
}

impl slide(collision: CollisionMap, pos: Vec3, velocity: Vec3, dt: float) -> Motion {
    out = Motion(pos=pos, velocity=velocity);
    remaining = dt;
    planes: list[Vec3] = [];
    for bump in range(4) {
        hit = collision.trace(out.pos, out.pos.add(out.velocity.scale(remaining)));
        if hit.start_solid {
            out.velocity = Vec3();
            return out;
        }
        out.pos = hit.end;
        if hit.fraction == 1.0 {
            break;
        }
        remaining *= 1.0 - hit.fraction;
        planes.append(hit.normal);
        if hit.normal.z == 0.0 {
            out.wall = hit.normal;
        }
        candidate = clip_velocity(out.velocity, hit.normal);
        for normal in planes {
            if candidate.dot(normal) < -0.00001 {
                crease = normal.cross(hit.normal).normalized();
                candidate = crease.scale(velocity.dot(crease));
                for other in planes {
                    if candidate.dot(other) < -0.00001 {
                        candidate = Vec3();
                    }
                }
            }
        }
        if candidate.dot(velocity) <= 0.0 {
            candidate = Vec3();
        }
        out.velocity = candidate;
    }
    return out;
}

impl step_slide(
    collision: CollisionMap,
    pos: Vec3,
    velocity: Vec3,
    dt: float,
    grounded: bool,
    air_step: bool = False,
    rise_needs_ground: bool = False,
    prefer_step: bool = False,
) -> Motion {
    flat = slide(collision, pos, velocity, dt);
    flat.wall = None;
    if not grounded and not air_step {
        return flat;
    }
    wanted = velocity.scale(dt);
    actual = flat.pos.sub(pos);
    if abs(actual.x - wanted.x) < 0.000001 and abs(actual.y - wanted.y) < 0.000001 {
        return flat;
    }
    if rise_needs_ground and velocity.z > 0.0 {
        below = collision.trace(pos, pos.add(Vec3(z=-18.0)));
        if below.fraction == 1.0 or below.normal.z < 0.7 {
            return flat;
        }
    }
    up = collision.trace(pos, pos.add(Vec3(z=18.0)));
    if up.start_solid or up.fraction < 1.0 {
        return flat;
    }
    raised = slide(collision, up.end, velocity, dt);
    down = collision.trace(raised.pos, raised.pos.add(Vec3(z=-18.25 if prefer_step else -18.0)));
    if down.start_solid or down.fraction == 1.0 or down.normal.z < 0.7 {
        return flat;
    }
    flat_delta = flat.pos.sub(pos);
    step_delta = down.end.sub(pos);
    if not prefer_step
        and step_delta.x * step_delta.x + step_delta.y * step_delta.y
            <= flat_delta.x * flat_delta.x + flat_delta.y * flat_delta.y
    {
        return flat;
    }
    return Motion(
        pos=down.end,
        velocity=clip_velocity(raised.velocity, down.normal),
        stepped=down.end.z - pos.z,
        wall=raised.wall,
    );
}

impl MovePlayer.integrate with Player entry {
    if self.dt <= 0.0 or self.dt > 0.05 {
        return;
    }
    if here.teleport_hold > 0.0 {
        here.teleport_hold = max(0.0, here.teleport_hold - self.dt);
        return;
    }
    pos = here.pos.sub(Vec3(z=self.collision.eye_height));
    freed = unstick(self.collision, pos);
    if freed is not pos {
        pos = freed;
        here.pos = pos.add(Vec3(z=self.collision.eye_height));
    }
    here.land_time = max(0.0, here.land_time - self.dt);
    here.teleport_time = max(0.0, here.teleport_time - self.dt);
    if not self.jump {
        here.jump_held = False;
    }
    haste = speed_scale(here);
    if empowered(here, "flight") {
        self.fly(here, pos, haste);
        return;
    }
    if here.water_jump_time > 0.0 {
        self.water_jump_move(here, pos);
        return;
    }
    self.climbing = here.land_time <= 0.0 and self.on_ladder(here, pos);
    if self.water_depth == 2 and here.land_time <= 0.0 and self.check_water_jump(here, pos) {
        self.water_jump_move(here, pos);
        return;
    }
    if self.water_depth >= 2 {
        self.swim(here, pos, haste);
        return;
    }
    self.walk(here, pos, haste);
}

impl MovePlayer.walk(body: Player, pos: Vec3, haste: float) {
    rules = self.profile;
    body.knockback_time = max(0.0, body.knockback_time - self.dt);
    was_grounded = body.grounded;
    ground = self.collision.trace(pos, pos.add(Vec3(z=-0.25)));
    rising = body.velocity.dot(ground.normal) > rules.kickoff_speed;
    body.grounded = not ground.start_solid
        and ground.fraction < 1.0
        and ground.normal.z >= 0.7
        and not (body.velocity.z > 0.0 and rising);
    if body.grounded {
        if not self.climbing {
            pos = ground.end;
        }
        if not was_grounded and body.fall_speed < 0.0 {
            self.landed = -body.fall_speed;
            if rules.land_hold and body.fall_speed < -200.0 {
                body.land_time = 0.2 if body.fall_speed < -400.0 else 0.144;
            }
        }
        body.fall_speed = 0.0;
    }
    wants_jump = body.grounded
        and self.jump
        and not body.jump_held
        and not body.crouched
        and body.land_time <= 0.0;
    if wants_jump and rules.jump_before_friction {
        self.take_off(body);
    }
    self.apply_friction(body, pos, body.grounded, False);
    if body.grounded and not self.climbing {
        body.velocity = body.velocity.sub(ground.normal.scale(body.velocity.dot(ground.normal)));
    }
    speed = body.walk_speed * haste;
    level = Vec3(x=self.wish.x, y=self.wish.y);
    ahead = self.command.y;
    if body.teleport_time > 0.0 and ahead < 0.0 {
        level = level.sub(forward_from(body.yaw, 0.0).scale(ahead));
        ahead = 0.0;
    }
    direction = level.normalized();
    wish = direction.scale(
        rules.command_speed(ahead, self.command.x, self.command.z, False, self.command_full, speed)
    );
    if self.climbing {
        wish = self.ladder_wish(body, wish);
    }
    if self.water_depth > 0 and rules.current_speed > 0.0 {
        push = rules.current_speed;
        if self.water_depth == 1 and body.grounded {
            push *= 0.5;
        }
        wish = wish.add(self.current.scale(push));
    }
    belt = ground.conveyor;
    if body.grounded and rules.conveyor_speed > 0.0 and belt is not None {
        wish = wish.add(belt.scale(rules.conveyor_speed));
    }
    wish_speed = min(wish.length(), speed);
    wish_direction = wish.normalized();
    if rules.can_duck and body.crouched and (body.grounded or rules.duck_slows_air) {
        wish_speed = min(wish_speed, rules.duck_speed * haste);
    }
    if rules.wade_slowdown > 0.0 and self.water_depth > 0 and body.grounded {
        wish_speed = min(
            wish_speed, speed * (1.0 - rules.wade_slowdown * float(self.water_depth) / 3.0)
        );
    }
    skidding = rules.knockback_skid and body.knockback_time > 0.0;
    if self.climbing {
        self.accelerate(body, wish_direction, wish_speed, rules.accelerate);
        if wish.z == 0.0 {
            settle = rules.gravity * self.dt;
            body.velocity.z = max(0.0, body.velocity.z - settle)
                if body.velocity.z > 0.0
                else min(0.0, body.velocity.z + settle);
        }
    } elif body.grounded {
        rise = body.velocity.z;
        self.accelerate(
            body, wish_direction, wish_speed, rules.air_accelerate if skidding else rules.accelerate
        );
        body.velocity.z = rise - (rules.gravity * self.dt if skidding else 0.0);
    } else {
        self.accelerate(
            body, wish_direction, wish_speed, rules.air_accelerate, rules.air_speed_cap
        );
    }
    if wants_jump and not rules.jump_before_friction {
        self.take_off(body);
    }
    if not body.grounded {
        if not self.climbing {
            body.velocity.z -= rules.gravity * self.dt;
        }
        body.fall_speed = body.velocity.z;
    }
    air_step = rules.air_step or (rules.wet_step and self.water_depth > 0);
    moved = step_slide(
        self.collision,
        pos,
        body.velocity,
        self.dt,
        body.grounded,
        air_step,
        rules.rise_needs_ground,
        rules.prefer_step,
    );
    if rules.wall_friction {
        self.rub_wall(body, moved);
    }
    if body.grounded and rules.follow_ground and not self.climbing {
        moved = self.follow_ground(pos, moved);
    }
    body.velocity = moved.velocity;
    body.pos = moved.pos.add(Vec3(z=self.collision.eye_height));
    self.stepped = moved.stepped;
}

impl MovePlayer.swim(body: Player, pos: Vec3, haste: float) {
    rules = self.profile;
    body.grounded = False;
    body.fall_speed = 0.0;
    if rules.swim_jump
        and self.jump
        and not (
            rules.swim_jump_guarded
            and (body.jump_held or body.land_time > 0.0 or body.velocity.z <= -300.0)
        )
    {
        body.velocity.z = 80.0
            if body.liquid_kind == 2
            else (50.0 if body.liquid_kind == 3 else 100.0);
    }
    self.apply_friction(body, pos, False, True);
    speed = body.walk_speed * haste;
    wish = Vec3(z=-60.0);
    if self.swim_wish.length() > 0.0 {
        wish = self.swim_wish.normalized().scale(
            rules.command_speed(
                self.command.y, self.command.x, self.command.z, True, self.command_full, speed
            ),
        );
    }
    if rules.current_speed > 0.0 {
        wish = wish.add(self.current.scale(rules.current_speed));
    }
    wish_speed = wish.length();
    direction = wish.normalized();
    if rules.swim_caps_wish {
        wish_speed = min(wish_speed, speed * rules.swim_scale);
    } else {
        wish_speed = min(wish_speed, speed) * rules.swim_scale;
    }
    if rules.swim_adds_by_speed {
        lacking = wish_speed - body.velocity.length();
        if wish_speed > 0.0 and lacking > 0.0 {
            body.velocity = body.velocity.add(
                direction.scale(min(lacking, rules.swim_accelerate * wish_speed * self.dt))
            );
        }
    } else {
        self.accelerate(body, direction, wish_speed, rules.swim_accelerate);
    }
    moved = step_slide(
        self.collision,
        pos,
        body.velocity,
        self.dt,
        False,
        True,
        rules.rise_needs_ground,
        rules.prefer_step,
    )
        if rules.swim_steps
        else slide(self.collision, pos, body.velocity, self.dt);
    body.velocity = moved.velocity;
    body.pos = moved.pos.add(Vec3(z=self.collision.eye_height));
    self.stepped = moved.stepped;
}

impl MovePlayer.fly(body: Player, pos: Vec3, haste: float) {
    rules = self.profile;
    body.grounded = False;
    self.apply_friction(body, pos, False, False, True);
    if self.swim_wish.length() > 0.0 {
        self.accelerate(
            body, self.swim_wish.normalized(), body.walk_speed * haste, rules.fly_accelerate
        );
    }
    moved = step_slide(
        self.collision,
        pos,
        body.velocity,
        self.dt,
        False,
        rules.air_step,
        rules.rise_needs_ground,
        rules.prefer_step,
    );
    body.velocity = moved.velocity;
    body.pos = moved.pos.add(Vec3(z=self.collision.eye_height));
}

impl MovePlayer.apply_friction(
    body: Player, pos: Vec3, grounded: bool, swimming: bool, flying: bool = False
) {
    rules = self.profile;
    velocity = body.velocity;
    flat = rules.flat_friction and grounded;
    speed = Vec3(x=velocity.x, y=velocity.y).length() if flat else velocity.length();
    if speed < 1.0 {
        body.velocity.x = 0.0;
        body.velocity.y = 0.0;
        return;
    }
    drop = 0.0;
    if (grounded or self.climbing) and not (rules.knockback_skid and body.knockback_time > 0.0) {
        friction = rules.friction;
        if rules.edge_friction != 1.0 and self.at_edge(pos, velocity) {
            friction *= rules.edge_friction;
        }
        drop += max(speed, rules.stop_speed) * friction * self.dt;
    }
    if self.water_depth > 0 and not self.climbing and (swimming or rules.wade_friction) {
        depth = float(self.water_depth) if rules.friction_by_depth else 1.0;
        drop += speed * rules.water_friction * depth * self.dt;
    }
    if flying {
        drop += speed * rules.flight_friction * self.dt;
    }
    body.velocity = velocity.scale(max(0.0, speed - drop) / speed);
}

impl MovePlayer.at_edge(pos: Vec3, velocity: Vec3) -> bool {
    heading = Vec3(x=velocity.x, y=velocity.y).normalized();
    start = pos.add(heading.scale(16.0)).add(Vec3(z=self.collision.hull_mins.z));
    return self.collision.trace_point(start, start.sub(Vec3(z=34.0))).fraction == 1.0;
}

impl MovePlayer.accelerate(
    body: Player, direction: Vec3, wish_speed: float, accel: float, cap: float = 0.0
) {
    target = min(wish_speed, cap) if cap > 0.0 else wish_speed;
    add = target - body.velocity.dot(direction);
    if add <= 0.0 {
        return;
    }
    body.velocity = body.velocity.add(direction.scale(min(add, accel * wish_speed * self.dt)));
}

impl MovePlayer.on_ladder(body: Player, pos: Vec3) -> bool {
    if not self.profile.climbs_ladders {
        return False;
    }
    ahead = Vec3(x=math.cos(body.yaw), y=math.sin(body.yaw));
    hit = self.collision.trace(pos, pos.add(ahead));
    return hit.fraction < 1.0 and hit.climbable;
}

impl MovePlayer.ladder_wish(body: Player, wish: Vec3) -> Vec3 {
    rules = self.profile;
    if abs(body.velocity.z) > rules.ladder_speed {
        return wish;
    }
    forward = self.wish.dot(Vec3(x=math.cos(body.yaw), y=math.sin(body.yaw))) > 0.01;
    tilt = math.radians(15.0);
    climb = 0.0;
    if forward and body.pitch >= tilt {
        climb = rules.ladder_speed;
    } elif forward and body.pitch <= -tilt {
        climb = -rules.ladder_speed;
    } elif self.command.z > 0.0 {
        climb = rules.ladder_speed;
    } elif self.command.z < 0.0 {
        climb = -rules.ladder_speed;
    }
    side = rules.ladder_side_speed;
    return Vec3(x=max(-side, min(side, wish.x)), y=max(-side, min(side, wish.y)), z=climb);
}

impl MovePlayer.rub_wall(body: Player, moved: Motion) {
    wall = moved.wall;
    if wall is None {
        return;
    }
    facing = wall.dot(forward_from(body.yaw, body.pitch)) + 0.5;
    if facing >= 0.0 {
        return;
    }
    side = moved.velocity.sub(wall.scale(wall.dot(moved.velocity)));
    moved.velocity.x = side.x * (1.0 + facing);
    moved.velocity.y = side.y * (1.0 + facing);
}

impl MovePlayer.follow_ground(start: Vec3, moved: Motion) -> Motion {
    run = Vec3(x=moved.pos.x - start.x, y=moved.pos.y - start.y).length();
    if run <= 0.0 {
        return moved;
    }
    drop = self.collision.trace(moved.pos, moved.pos.add(Vec3(z=-(run * 1.02 + 0.25))));
    if drop.start_solid or drop.fraction == 1.0 or drop.normal.z < 0.7 {
        return moved;
    }
    moved.pos = drop.end;
    moved.velocity = moved.velocity.sub(drop.normal.scale(moved.velocity.dot(drop.normal)));
    return moved;
}

impl MovePlayer.take_off(body: Player) {
    rules = self.profile;
    rise = rules.jump_speed;
    if rules.jump_adds {
        rise = body.velocity.z + rules.jump_speed;
        if rules.jump_at_least {
            rise = max(rules.jump_speed, rise);
        }
    }
    body.velocity.z = rise;
    body.grounded = False;
    body.jump_held = True;
    self.jumped = True;
}

impl MovePlayer.check_water_jump(body: Player, pos: Vec3) -> bool {
    rules = self.profile;
    ahead = Vec3(x=math.cos(body.yaw), y=math.sin(body.yaw));
    low = pos.add(Vec3(z=rules.water_jump_low));
    waist = self.collision.trace_point(low, low.add(ahead.scale(rules.water_jump_reach)));
    if waist.fraction >= 1.0 or waist.start_solid {
        return False;
    }
    high = pos.add(Vec3(z=rules.water_jump_high));
    if self.collision.trace_point(high, high.add(ahead.scale(rules.water_jump_reach))).fraction
        < 1.0
    {
        return False;
    }
    if rules.water_jump_into_wall {
        body.velocity = Vec3(x=-waist.normal.x, y=-waist.normal.y).scale(rules.water_jump_push);
    } elif rules.water_jump_pitched {
        body.velocity = forward_from(body.yaw, body.pitch).scale(rules.water_jump_push);
    } else {
        body.velocity = ahead.scale(rules.water_jump_push);
    }
    body.velocity.z = rules.water_jump_lift;
    body.water_jump_time = 2.0;
    body.grounded = False;
    body.jump_held = True;
    self.water_jumped = True;
    return True;
}

impl MovePlayer.water_jump_move(body: Player, pos: Vec3) {
    rules = self.profile;
    body.water_jump_time = max(0.0, body.water_jump_time - self.dt);
    if rules.water_jump_holds {
        if self.water_depth == 0 {
            body.water_jump_time = 0.0;
            body.velocity.z -= rules.gravity * self.dt;
        }
    } else {
        body.velocity.z -= rules.gravity * self.dt;
        if body.velocity.z < 0.0 {
            body.water_jump_time = 0.0;
        }
    }
    moved = step_slide(
        self.collision,
        pos,
        body.velocity,
        self.dt,
        False,
        not rules.water_jump_holds,
        rules.rise_needs_ground,
    );
    if rules.water_jump_holds and body.water_jump_time > 0.0 {
        moved.velocity.x = body.velocity.x;
        moved.velocity.y = body.velocity.y;
    }
    body.velocity = moved.velocity;
    body.pos = moved.pos.add(Vec3(z=self.collision.eye_height));
}

impl SetStance.update with Player entry {
    if self.dt <= 0.0 {
        return;
    }
    rules = self.profile;
    here.walk_speed = rules.max_speed;
    if not rules.can_duck {
        return;
    }
    origin = here.pos.sub(Vec3(z=self.collision.eye_height));
    wanted = self.crouch;
    if wanted and rules.duck_needs_ground and not here.crouched {
        ground = self.collision.trace(origin, origin.add(Vec3(z=-0.25)));
        wanted = not ground.start_solid and ground.fraction < 1.0 and ground.normal.z >= 0.7;
    }
    if not wanted and here.crouched {
        if self.collision.trace(origin, origin, top_drop=0.0).start_solid {
            return;
        }
    }
    here.crouched = wanted;
    self.collision.top_drop = rules.duck_top_drop if wanted else 0.0;
    self.collision.eye_height = rules.duck_eye_height if wanted else rules.stand_eye_height;
    here.pos = origin.add(Vec3(z=self.collision.eye_height));
}
