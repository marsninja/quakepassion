impl up_radians(degrees: float) -> float {
    return -math.radians(degrees);
}

impl quake_pitch(pitch: float) -> float {
    return -math.degrees(pitch);
}

impl flat_speed(velocity: Vec3) -> float {
    return math.sqrt(velocity.x * velocity.x + velocity.y * velocity.y);
}

impl ViewSway.reset {}

impl ViewSway.recoil(back: float, shake: float, twist: list[float]) {}

impl ViewSway.tick(player: Player, moving: bool, dt: float) {}

impl ViewSway.landed {}

impl ViewSway.place(player: Player, base: ViewBase, clock: float, share: float) -> ViewPlacement {
    yaw = base.yaw;
    pitch = base.pitch + up_radians(base.kick_pitch) + math.radians(base.punch);
    roll = math.radians(base.kick_roll);
    return ViewPlacement(
        eye=base.eye,
        yaw=yaw,
        pitch=pitch,
        roll=roll,
        gun=base.eye,
        gun_yaw=yaw,
        gun_pitch=pitch,
        gun_roll=roll,
    );
}

impl q1_view_bob(clock: float, speed: float) -> float {
    cycle = clock - float(int(clock / 0.6)) * 0.6;
    cycle /= 0.6;
    if cycle < 0.5 {
        cycle = math.pi * cycle / 0.5;
    } else {
        cycle = math.pi + math.pi * (cycle - 0.5) / 0.5;
    }
    bob = speed * 0.02;
    bob = bob * 0.3 + bob * 0.7 * math.sin(cycle);
    return max(-7.0, min(4.0, bob));
}

impl q1_view_roll(yaw: float, velocity: Vec3) -> float {
    side = velocity.dot(right_from(yaw));
    sign = -1.0 if side < 0.0 else 1.0;
    side = abs(side);
    if side < 200.0 {
        side = side * 2.0 / 200.0;
    } else {
        side = 2.0;
    }
    return side * sign;
}

impl Q1ViewSway.place(player: Player, base: ViewBase, clock: float, share: float) -> ViewPlacement {
    bob = q1_view_bob(clock, flat_speed(player.velocity));
    eye = base.eye.add(Vec3(z=bob));
    pitch = base.pitch + up_radians(base.kick_pitch);
    gun = base.eye.add(forward_from(base.yaw, base.pitch).scale(bob * 0.4)).add(
        Vec3(z=bob + (2.0 if base.barred else 0.0))
    );
    return ViewPlacement(
        eye=eye,
        yaw=base.yaw,
        pitch=pitch + math.radians(base.punch),
        roll=math.radians(base.kick_roll + q1_view_roll(base.yaw, player.velocity)),
        gun=gun,
        gun_yaw=base.yaw,
        gun_pitch=pitch,
        gun_roll=0.0,
    );
}

impl Q2ViewFrame.blend(other: Q2ViewFrame, share: float) -> Q2ViewFrame {
    return Q2ViewFrame(
        lift=self.lift + (other.lift - self.lift) * share,
        pitch=self.pitch + (other.pitch - self.pitch) * share,
        yaw=self.yaw + (other.yaw - self.yaw) * share,
        roll=self.roll + (other.roll - self.roll) * share,
        kick=self.kick.lerp(other.kick, share),
        gun_pitch=self.gun_pitch + (other.gun_pitch - self.gun_pitch) * share,
        gun_yaw=self.gun_yaw + (other.gun_yaw - self.gun_yaw) * share,
        gun_roll=self.gun_roll + (other.gun_roll - self.gun_roll) * share,
    );
}

impl Q2ViewSway.reset {
    self.bobtime = 0.0;
    self.bobmove = 0.0;
    self.frame_clock = 0.0;
    self.started = False;
    self.last = Q2ViewFrame();
    self.current = Q2ViewFrame();
    self.share_was = 0.0;
    self.kick_back = 0.0;
    self.kick_shake = 0.0;
    self.kick_twist = [];
}

impl Q2ViewSway.recoil(back: float, shake: float, twist: list[float]) {
    self.kick_back = back;
    self.kick_shake = shake;
    self.kick_twist = twist;
}

impl Q2ViewSway.crandom -> float {
    self.dice = (self.dice * 48271) % 2147483647;
    return float(self.dice) / 2147483647.0 * 2.0 - 1.0;
}

impl Q2ViewSway.tick(player: Player, moving: bool, dt: float) {
    self.share_was = self.frame_clock / 0.1;
    self.frame_clock += dt;
    if self.frame_clock < 0.1 - 0.000001 {
        return;
    }
    self.frame_clock = max(0.0, self.frame_clock - 0.1);
    self.share_was = 0.0;
    self.last = self.current;
    self.current = self.server_frame(player);
}

impl Q2ViewSway.server_frame(player: Player) -> Q2ViewFrame {
    velocity = player.velocity;
    xyspeed = flat_speed(velocity);
    if xyspeed < 5.0 {
        self.bobmove = 0.0;
        self.bobtime = 0.0;
    } elif player.grounded {
        self.bobmove = 0.25 if xyspeed > 210.0 else (0.125 if xyspeed > 100.0 else 0.0625);
    }
    self.bobtime += self.bobmove;
    bobtime = self.bobtime * (4.0 if player.crouched else 1.0);
    odd = int(bobtime) % 2 == 1;
    fracsin = abs(math.sin(bobtime * math.pi));
    ducked = 6.0 if player.crouched else 1.0;
    forward = forward_from(player.yaw, player.pitch);
    right = right_from(player.yaw);
    view = Q2ViewFrame();
    view.pitch = velocity.dot(forward) * 0.002 + fracsin * 0.002 * xyspeed * ducked;
    swing = fracsin * 0.002 * xyspeed * ducked;
    view.roll = velocity.dot(right) * 0.005 + (-swing if odd else swing);
    view.lift = min(6.0, fracsin * xyspeed * 0.005);
    view.gun_roll = xyspeed * fracsin * 0.005;
    view.gun_yaw = xyspeed * fracsin * 0.01;
    if odd {
        view.gun_roll = -view.gun_roll;
        view.gun_yaw = -view.gun_yaw;
    }
    view.gun_pitch = xyspeed * fracsin * 0.005;
    yaw = math.degrees(player.yaw);
    pitch = quake_pitch(player.pitch);
    if not self.started {
        self.started = True;
        self.old_yaw = yaw;
        self.old_pitch = pitch;
    }
    turned = [self.old_pitch - pitch, self.old_yaw - yaw];
    for axis in range(2) {
        delta = turned[axis];
        while delta > 180.0 {
            delta -= 360.0;
        }
        while delta < -180.0 {
            delta += 360.0;
        }
        delta = max(-45.0, min(45.0, delta));
        if axis == 1 {
            view.gun_roll += 0.1 * delta;
            view.gun_yaw += 0.2 * delta;
        } else {
            view.gun_pitch += 0.2 * delta;
        }
    }
    self.old_yaw = yaw;
    self.old_pitch = pitch;
    view.kick = forward.scale(-self.kick_back);
    if self.kick_shake > 0.0 {
        view.kick = view.kick.add(
            Vec3(
                x=self.crandom() * self.kick_shake,
                y=self.crandom() * self.kick_shake,
                z=self.crandom() * self.kick_shake,
            ),
        );
    }
    if len(self.kick_twist) == 3 {
        view.pitch += self.crandom() * self.kick_twist[0];
        view.yaw += self.crandom() * self.kick_twist[1];
        view.roll += self.crandom() * self.kick_twist[2];
    }
    self.kick_back = 0.0;
    self.kick_shake = 0.0;
    self.kick_twist = [];
    return view;
}

impl Q2ViewSway.place(player: Player, base: ViewBase, clock: float, share: float) -> ViewPlacement {
    through = self.share_was + (self.frame_clock / 0.1 - self.share_was) * share;
    view = self.last.blend(self.current, max(0.0, min(1.0, through)));
    eye = base.eye.add(Vec3(z=view.lift)).add(view.kick);
    yaw = base.yaw + math.radians(view.yaw);
    pitch = base.pitch + up_radians(base.kick_pitch + view.pitch) + math.radians(base.punch);
    roll = math.radians(base.kick_roll + view.roll);
    return ViewPlacement(
        eye=eye,
        yaw=yaw,
        pitch=pitch,
        roll=roll,
        gun=eye,
        gun_yaw=yaw + math.radians(view.gun_yaw),
        gun_pitch=pitch + up_radians(view.gun_pitch),
        gun_roll=roll + math.radians(view.gun_roll),
    );
}

impl Q3ViewSway.reset {
    self.cycle = 0.0;
    self.cycle_was = 0.0;
}

impl Q3ViewSway.tick(player: Player, moving: bool, dt: float) {
    self.cycle_was = self.cycle;
    if not player.grounded {
        return;
    }
    if not moving {
        if flat_speed(player.velocity) < 5.0 {
            self.cycle = 0.0;
            self.cycle_was = 0.0;
        }
        return;
    }
    rate = 0.5 if player.crouched else 0.4;
    self.cycle = (self.cycle + rate * dt * 1000.0) % 256.0;
}

impl Q3ViewSway.landed {
    self.cycle = 0.0;
    self.cycle_was = 0.0;
}

impl Q3ViewSway.place(player: Player, base: ViewBase, clock: float, share: float) -> ViewPlacement {
    cycle = self.cycle;
    if cycle < self.cycle_was {
        cycle += 256.0;
    }
    cycle = (self.cycle_was + (cycle - self.cycle_was) * share) % 256.0;
    odd = cycle >= 128.0;
    fracsin = abs(math.sin((cycle % 128.0) / 127.0 * math.pi));
    velocity = player.velocity;
    xyspeed = flat_speed(velocity);
    forward = forward_from(player.yaw, player.pitch);
    right = right_from(player.yaw);
    view_pitch = velocity.dot(forward) * 0.002;
    view_roll = velocity.dot(right) * 0.005;
    speed = max(200.0, xyspeed);
    ducked = 3.0 if player.crouched else 1.0;
    view_pitch += fracsin * 0.002 * speed * ducked;
    swing = fracsin * 0.002 * speed * ducked;
    view_roll += -swing if odd else swing;
    eye = base.eye.add(Vec3(z=min(6.0, fracsin * xyspeed * 0.005)));
    yaw = base.yaw;
    pitch = base.pitch + up_radians(base.kick_pitch + view_pitch) + math.radians(base.punch);
    roll = math.radians(base.kick_roll + view_roll);
    scale = -xyspeed if odd else xyspeed;
    drift = (xyspeed + 40.0) * math.sin(clock) * 0.01;
    return ViewPlacement(
        eye=eye,
        yaw=yaw,
        pitch=pitch,
        roll=roll,
        gun=eye.sub(Vec3(z=base.dip * 0.25)),
        gun_yaw=yaw + math.radians(scale * fracsin * 0.01 + drift),
        gun_pitch=pitch + up_radians(xyspeed * fracsin * 0.005 + drift),
        gun_roll=roll + math.radians(scale * fracsin * 0.005 + drift),
    );
}

impl view_sway_for(game: str) -> ViewSway {
    if game == "q1" {
        return Q1ViewSway();
    }
    if game == "q2" {
        return Q2ViewSway();
    }
    if game == "q3" {
        return Q3ViewSway();
    }
    return ViewSway();
}
