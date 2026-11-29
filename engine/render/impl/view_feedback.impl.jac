impl ViewFeedback.reset(game: str) {
    self.game = game;
    self.sway = view_sway_for(game);
    self.step_was = 0.0;
    self.carried = 0.0;
    self.carried_was = 0.0;
    self.duck_time = 0.0;
    self.duck_was = 0.0;
    self.damage_level = 0.0;
    self.kick_time = 0.0;
    self.bonus = 0.0;
    self.fall_time = 0.0;
    self.land_time = 0.0;
    self.blob_time = 0.0;
    self.flash_time = 0.0;
    self.step_ready = False;
    self.step_time = 0.0;
}

impl ViewFeedback.take_damage(player: Player) {
    blood = float(player.damage_blood);
    armor = float(player.damage_armor);
    source = player.damage_from;
    player.damage_blood = 0;
    player.damage_armor = 0;
    player.damage_from = None;
    if blood + armor <= 0.0 {
        return;
    }
    self.flashes = (1 if blood > 0.0 else 0) | (2 if armor > 0.0 else 0);
    self.flash_time = 0.1;
    ahead = forward_from(player.yaw, 0.0);
    side = right_from(player.yaw);
    toward = Vec3();
    if source is not None {
        toward = source.sub(player.pos).normalized();
    }
    if self.game == "q1" {
        count = max(10.0, blood * 0.5 + armor * 0.5);
        self.damage_level = min(150.0, max(0.0, self.damage_level) + 3.0 * count);
        if armor > blood {
            self.damage_color = Vec3(x=200.0, y=100.0, z=100.0);
        } elif armor > 0.0 {
            self.damage_color = Vec3(x=220.0, y=50.0, z=50.0);
        } else {
            self.damage_color = Vec3(x=255.0, y=0.0, z=0.0);
        }
        self.kick_roll = count * toward.dot(side) * 0.6;
        self.kick_pitch = count * toward.dot(ahead) * 0.6;
        self.kick_time = 0.5;
    } elif self.game == "q2" {
        total = blood + armor;
        count = max(10.0, total);
        self.damage_level = max(0.2, min(0.6, max(0.0, self.damage_level) + count * 0.01));
        self.damage_color = Vec3(x=1.0, y=0.0, z=0.0).scale(blood / total).add(
            Vec3(x=1.0, y=1.0, z=1.0).scale(armor / total)
        );
        if player.health > 0 and source is not None {
            kick = min(50.0, max(count * 0.5, total * 100.0 / float(max(1, player.health))));
            self.kick_roll = kick * toward.dot(side) * 0.3;
            self.kick_pitch = -kick * toward.dot(ahead) * 0.3;
            self.kick_time = 0.5;
        }
    } elif self.game == "q3" {
        scale = 1.0 if player.health < 40 else 40.0 / float(player.health);
        kick = max(5.0, min(10.0, (blood + armor) * scale));
        if source is None {
            self.blob_x = 0.0;
            self.blob_y = 0.0;
            self.kick_roll = 0.0;
            self.kick_pitch = -kick;
        } else {
            front = toward.dot(ahead);
            left = -toward.dot(side);
            up = toward.z;
            flat = max(0.1, math.sqrt(front * front + left * left));
            self.kick_roll = kick * left;
            self.kick_pitch = -kick * front;
            self.blob_x = max(-1.0, min(1.0, -left / max(0.1, front)));
            self.blob_y = max(-1.0, min(1.0, up / flat));
        }
        self.blob_value = kick;
        self.blob_time = 0.5;
        self.kick_time = 0.5;
    }
}

impl ViewFeedback.recoil(back: float, shake: float, twist: list[float]) {
    self.sway.recoil(back, shake, twist);
}

impl ViewFeedback.pickup {
    if self.game == "q1" {
        self.bonus = 50.0;
    } elif self.game == "q2" {
        self.bonus = 0.25;
    }
}

impl ViewFeedback.landing(kick: float, drop: float) {
    self.sway.landed();
    if kick > 0.0 {
        self.fall_pitch = kick;
        self.fall_time = 0.3;
    }
    if drop > 0.0 {
        self.land_drop = drop;
        self.land_time = 0.3;
    }
}

impl ViewFeedback.advance(dt: float) {
    if self.game == "q1" {
        self.damage_level = max(0.0, self.damage_level - 150.0 * dt);
        self.bonus = max(0.0, self.bonus - 100.0 * dt);
    } else {
        self.damage_level = max(0.0, self.damage_level - 0.6 * dt);
        self.bonus = max(0.0, self.bonus - 1.0 * dt);
    }
    self.kick_time = max(0.0, self.kick_time - dt);
    self.fall_time = max(0.0, self.fall_time - dt);
    self.land_time = max(0.0, self.land_time - dt);
    self.blob_time = max(0.0, self.blob_time - dt);
    self.flash_time = max(0.0, self.flash_time - dt);
}

impl ViewFeedback.tick(player: Player, moving: bool, dt: float) {
    self.step_was = self.step_offset();
    self.carried_was = self.carried;
    self.duck_was = self.duck_offset();
    self.duck_time = max(0.0, self.duck_time - dt);
    self.step_time = max(0.0, self.step_time - dt);
    self.sway.tick(player, moving, dt);
}

impl ViewFeedback.step(rise: float) {
    if self.game == "q2" {
        if rise > 7.875 and rise < 20.0 {
            self.step_change = rise;
            self.step_time = 0.1;
        }
    } elif self.game == "q3" {
        if rise <= 2.0 {
            return;
        }
        size = 4.0 if rise < 7.0 else (8.0 if rise < 11.0 else (12.0 if rise < 15.0 else 16.0));
        left = self.step_change * self.step_time / 0.2;
        self.step_change = min(32.0, left + size);
        self.step_time = 0.2;
    }
}

impl ViewFeedback.ride(rise: float) {
    if self.game == "q1" {
        self.carried += rise;
    }
}

impl ViewFeedback.climb(z: float, grounded: bool, dt: float, share: float = 1.0) -> float {
    if self.game == "q1" {
        footing = z - (self.carried_was + (self.carried - self.carried_was) * share);
        if self.step_ready and grounded and footing > self.step_z {
            self.step_z = max(footing - 12.0, min(footing, self.step_z + 80.0 * dt));
        } else {
            self.step_z = footing;
        }
        self.step_ready = True;
        return footing - self.step_z;
    }
    return self.step_was + (self.step_offset() - self.step_was) * share;
}

impl ViewFeedback.duck(change: float) {
    if self.game in ["q2", "q3"] {
        self.duck_change = change;
        self.duck_time = 0.1;
    }
}

impl ViewFeedback.duck_offset -> float {
    if self.duck_time <= 0.0 {
        return 0.0;
    }
    return self.duck_change * self.duck_time / 0.1;
}

impl ViewFeedback.step_offset -> float {
    if self.game not in ["q2", "q3"] or self.step_time <= 0.0 {
        return 0.0;
    }
    return self.step_change * self.step_time / (0.1 if self.game == "q2" else 0.2);
}

impl ViewFeedback.status_flashes -> int {
    return self.flashes if self.flash_time > 0.0 else 0;
}

impl ViewFeedback.kick_share -> float {
    if self.kick_time <= 0.0 {
        return 0.0;
    }
    if self.game == "q3" {
        elapsed = 0.5 - self.kick_time;
        if elapsed < 0.1 {
            return elapsed / 0.1;
        }
        return max(0.0, 1.0 - (elapsed - 0.1) / 0.4);
    }
    return self.kick_time / 0.5;
}

impl ViewFeedback.pitch -> float {
    return self.kick_share() * self.kick_pitch + self.fall_pitch * self.fall_time / 0.3;
}

impl ViewFeedback.roll -> float {
    return self.kick_share() * self.kick_roll;
}

impl ViewFeedback.eye_drop -> float {
    if self.game == "q2" {
        return self.fall_pitch * 0.4 * self.fall_time / 0.3;
    }
    if self.land_time <= 0.0 {
        return 0.0;
    }
    elapsed = 0.3 - self.land_time;
    share = elapsed / 0.15 if elapsed < 0.15 else max(0.0, 1.0 - (elapsed - 0.15) / 0.15);
    return self.land_drop * share;
}

impl ViewFeedback.place(
    player: Player,
    body: Vec3,
    grounded: bool,
    frame_dt: float,
    clock: float,
    share: float,
    punch: float,
    dead: bool = False,
    intermission: bool = False,
    collision: CollisionMap | None = None,
) -> ViewPlacement {
    if intermission {
        yaw = player.yaw;
        pitch = player.pitch;
        roll = 0.0;
        if self.game == "q1" {
            roll = math.radians(math.sin(clock * 0.5) * 0.1);
            pitch -= math.radians(math.sin(clock) * 0.3);
            yaw += math.radians(math.sin(clock * 2.0) * 0.3);
        }
        return ViewPlacement(
            eye=body,
            yaw=yaw,
            pitch=pitch,
            roll=roll,
            gun=body,
            gun_yaw=yaw,
            gun_pitch=pitch,
            gun_roll=roll,
        );
    }
    dip = self.eye_drop();
    sink = dip
        + self.climb(body.z, grounded, frame_dt, share)
        + self.duck_was
        + (self.duck_offset() - self.duck_was) * share;
    if dead {
        if self.game == "q3" {
            return third_person_view(body, killer_yaw(player), 0.0, collision);
        }
        return death_view(player, self.game, body);
    }
    return self.sway.place(
        player,
        ViewBase(
            eye=body.sub(Vec3(z=sink)),
            yaw=player.yaw,
            pitch=player.pitch,
            kick_pitch=self.pitch(),
            kick_roll=self.roll(),
            punch=punch,
            dip=dip,
            barred=self.barred,
        ),
        clock,
        share,
    );
}

impl ViewFeedback.tints(liquid: int, submerged: bool) -> list[ScreenTint] {
    layers: list[ScreenTint] = [];
    if self.game == "q1" {
        if submerged and liquid == 1 {
            layers.append(ScreenTint(r=130, g=80, b=50, a=128));
        } elif submerged and liquid == 2 {
            layers.append(ScreenTint(r=0, g=25, b=5, a=150));
        } elif submerged and liquid == 3 {
            layers.append(ScreenTint(r=255, g=80, b=0, a=150));
        }
        if self.damage_level > 0.0 {
            layers.append(
                ScreenTint(
                    r=int(self.damage_color.x),
                    g=int(self.damage_color.y),
                    b=int(self.damage_color.z),
                    a=int(min(255.0, self.damage_level)),
                ),
            );
        }
        if self.bonus > 0.0 {
            layers.append(ScreenTint(r=215, g=186, b=69, a=int(self.bonus)));
        }
    } elif self.game == "q2" {
        if submerged and liquid == 3 {
            layers.append(ScreenTint(r=255, g=77, b=0, a=153));
        } elif submerged and liquid == 2 {
            layers.append(ScreenTint(r=0, g=25, b=13, a=153));
        } elif submerged and liquid == 1 {
            layers.append(ScreenTint(r=128, g=77, b=51, a=102));
        }
        if self.damage_level > 0.0 {
            layers.append(
                ScreenTint(
                    r=int(255.0 * self.damage_color.x),
                    g=int(255.0 * self.damage_color.y),
                    b=int(255.0 * self.damage_color.z),
                    a=int(255.0 * self.damage_level),
                ),
            );
        }
        if self.bonus > 0.0 {
            layers.append(ScreenTint(r=217, g=179, b=77, a=int(255.0 * self.bonus)));
        }
    }
    return layers;
}

impl ViewFeedback.blob -> list[float] {
    if self.game != "q3" or self.blob_time <= 0.0 or self.blob_value <= 0.0 {
        return [];
    }
    fade = self.blob_time / 0.5;
    return [self.blob_x, self.blob_y, self.blob_value * 3.0, fade * 200.0 / 255.0];
}

impl killer_yaw(player: Player) -> float {
    killer = player.killer;
    if killer is not None and killer is not player {
        toward = killer.pos.sub(player.pos);
        if abs(toward.x) + abs(toward.y) > 0.001 {
            return math.atan2(toward.y, toward.x);
        }
    }
    return player.yaw;
}

impl death_view(player: Player, game: str, eye: Vec3) -> ViewPlacement {
    yaw = player.yaw;
    pitch = player.pitch;
    roll = math.radians(80.0);
    if game != "q1" {
        yaw = killer_yaw(player);
        pitch = math.radians(15.0);
        roll = math.radians(40.0);
    }
    return ViewPlacement(
        eye=eye,
        yaw=yaw,
        pitch=pitch,
        roll=roll,
        gun=eye,
        gun_yaw=yaw,
        gun_pitch=pitch,
        gun_roll=roll,
    );
}

impl third_person_view(
    eye: Vec3, yaw: float, pitch: float, collision: CollisionMap | None = None
) -> ViewPlacement {
    focus = eye.add(forward_from(yaw, -math.radians(min(pitch, 45.0))).scale(512.0));
    view = eye.add(Vec3(z=8.0)).sub(forward_from(yaw, -math.radians(pitch * 0.5)).scale(40.0));
    if collision is not None {
        box = collision.for_body(
            0.0, 0.0, Vec3(x=-4.0, y=-4.0, z=-4.0), Vec3(x=4.0, y=4.0, z=4.0), "solid"
        );
        hit = box.trace(eye, view);
        if hit.fraction < 1.0 {
            view = box.trace(eye, hit.end.add(Vec3(z=(1.0 - hit.fraction) * 32.0))).end;
        }
    }
    toward = focus.sub(view);
    aim = math.atan2(toward.z, max(1.0, math.sqrt(toward.x * toward.x + toward.y * toward.y)));
    return ViewPlacement(
        eye=view, yaw=yaw, pitch=aim, roll=0.0, gun=view, gun_yaw=yaw, gun_pitch=aim, gun_roll=0.0
    );
}
