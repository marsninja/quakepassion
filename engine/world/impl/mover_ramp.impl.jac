impl q2_mover_ramp(kind: str, fields: dict[str, str], speed: float) -> MoverRamp | None {
    accel = atof(fields.get("accel", "0"));
    decel = atof(fields.get("decel", "0"));
    if kind == "func_plat" {
        return MoverRamp(
            accel=accel * 0.1 if accel != 0.0 else 5.0, decel=decel * 0.1 if decel != 0.0 else 5.0
        );
    }
    if kind not in ["func_door", "func_water"] {
        return None;
    }
    if accel == 0.0 {
        accel = speed;
    }
    if decel == 0.0 {
        decel = speed;
    }
    if accel == speed and decel == speed {
        return None;
    }
    return MoverRamp(accel=accel * 0.1, decel=decel * 0.1);
}

impl acceleration_distance(target: float, rate: float) -> float {
    return target * ((target / rate) + 1.0) / 2.0;
}

impl calc_accelerated_move(ramp: MoverRamp, speed: float, remaining: float) {
    ramp.move_speed = speed;
    if remaining < ramp.accel {
        ramp.current_speed = remaining;
        return;
    }
    accel_dist = acceleration_distance(speed, ramp.accel);
    decel_dist = acceleration_distance(speed, ramp.decel);
    if remaining - accel_dist - decel_dist < 0.0 {
        f = (ramp.accel + ramp.decel) / (ramp.accel * ramp.decel);
        ramp.move_speed = (-2.0 + math.sqrt(4.0 - 4.0 * f * (-2.0 * remaining))) / (2.0 * f);
        decel_dist = acceleration_distance(ramp.move_speed, ramp.decel);
    }
    ramp.decel_distance = decel_dist;
}

impl accelerate(ramp: MoverRamp, speed: float, remaining: float) {
    if remaining <= ramp.decel_distance {
        if remaining < ramp.decel_distance {
            if ramp.next_speed != 0.0 {
                ramp.current_speed = ramp.next_speed;
                ramp.next_speed = 0.0;
                return;
            }
            if ramp.current_speed > ramp.decel {
                ramp.current_speed -= ramp.decel;
            }
        }
        return;
    }
    if ramp.current_speed == ramp.move_speed
        and remaining - ramp.current_speed < ramp.decel_distance
    {
        p1_distance = remaining - ramp.decel_distance;
        p2_distance = ramp.move_speed * (1.0 - (p1_distance / ramp.move_speed));
        distance = p1_distance + p2_distance;
        ramp.current_speed = ramp.move_speed;
        ramp.next_speed = ramp.move_speed - ramp.decel * (p2_distance / distance);
        return;
    }
    if ramp.current_speed < speed {
        old_speed = ramp.current_speed;
        ramp.current_speed = min(speed, ramp.current_speed + ramp.accel);
        if remaining - ramp.current_speed >= ramp.decel_distance {
            return;
        }
        p1_distance = remaining - ramp.decel_distance;
        p1_speed = (old_speed + ramp.move_speed) / 2.0;
        p2_distance = ramp.move_speed * (1.0 - (p1_distance / p1_speed));
        distance = p1_distance + p2_distance;
        ramp.current_speed = (p1_speed * (p1_distance / distance))
            + (ramp.move_speed * (p2_distance / distance));
        ramp.next_speed = ramp.move_speed - ramp.decel * (p2_distance / distance);
    }
}

impl accel_think(ramp: MoverRamp, speed: float, remaining: float) {
    if ramp.current_speed == 0.0 {
        calc_accelerated_move(ramp, speed, remaining);
    }
    accelerate(ramp, speed, remaining);
    if remaining <= ramp.current_speed {
        ramp.current_speed = remaining;
    }
}

impl ramp_step(
    ramp: MoverRamp, direction: int, remaining: float, speed: float, dt: float
) -> float {
    if ramp.heading != direction {
        ramp.heading = direction;
        ramp.current_speed = 0.0;
        ramp.next_speed = 0.0;
        ramp.frame_left = RAMP_FRAME;
    }
    travel = 0.0;
    left = dt;
    while left > 0.0000001 {
        if ramp.frame_left <= 0.0000001 {
            ramp.frame_left += RAMP_FRAME;
            accel_think(ramp, speed * RAMP_FRAME, max(0.0, remaining - travel));
        }
        span = min(left, ramp.frame_left);
        travel += ramp.current_speed / RAMP_FRAME * span;
        ramp.frame_left -= span;
        left -= span;
    }
    return min(travel, remaining);
}

impl ramp_rest(ramp: MoverRamp) {
    ramp.heading = 0;
    ramp.current_speed = 0.0;
    ramp.next_speed = 0.0;
}
