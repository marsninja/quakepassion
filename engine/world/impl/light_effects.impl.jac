impl light_jitter(origin: Vec3, salt: float = 0.0) -> float {
    return float(int(impact_roll(origin, 11.0 + salt) * 32.0));
}

impl missile_light(projectile: Projectile, origin: Vec3) -> FlashLight | None {
    effect = projectile.effect;
    if effect in ["q1_rocket", "q1_lavaball"] and projectile.phase == 0 {
        return FlashLight(origin=origin, color=LIGHT_WHITE, radius=200.0);
    }
    if effect == "q1_laser" and projectile.phase == 0 {
        return FlashLight(origin=origin, color=LIGHT_WHITE, radius=200.0 + light_jitter(origin));
    }
    if effect in ["q2_rocket", "q2_bolt", "q2_hyperbolt"] and projectile.phase == 0 {
        return FlashLight(origin=origin, color=Vec3(x=1.0, y=1.0), radius=200.0);
    }
    if effect == "q2_bfg" {
        if projectile.phase == 0 {
            return FlashLight(origin=origin, color=Vec3(y=1.0), radius=200.0);
        }
        ramp = [300.0, 400.0, 600.0, 300.0, 150.0, 75.0];
        frame = int(max(0.0, 0.5 - projectile.remaining) * 10.0);
        return FlashLight(origin=origin, color=Vec3(y=1.0), radius=ramp[min(frame, len(ramp) - 1)]);
    }
    if effect == "q3_rocket" and projectile.phase == 0 {
        return FlashLight(origin=origin, color=Vec3(x=1.0, y=0.75), radius=200.0);
    }
    return None;
}

impl explosion_light(blast: Explosion, game: str) -> FlashLight | None {
    if blast.light_radius <= 0.0 {
        return None;
    }
    age = max(0.0, blast.age);
    radius = blast.light_radius;
    if game == "q1" {
        radius = blast.light_radius - 300.0 * age;
        if age > 0.5 {
            return None;
        }
        return FlashLight(origin=blast.pos, color=LIGHT_WHITE, radius=radius)
            if radius > 0.0
            else None;
    }
    if game == "q2" {
        frame = float(int(age * 10.0));
        radius = blast.light_radius * (16.0 - frame) / 16.0;
    } elif game == "q3" {
        share = age / max(0.001, blast.lifetime);
        radius = blast.light_radius * (1.0 if share < 0.5 else max(0.0, 1.0 - (share - 0.5) * 2.0));
    } else {
        fade = max(0.0, 1.0 - age / max(0.001, blast.lifetime));
        return FlashLight(
            origin=blast.pos,
            color=blast.light.scale(fade),
            radius=blast.light_radius * (0.5 + 0.5 * fade),
        );
    }
    return FlashLight(origin=blast.pos, color=blast.light, radius=radius) if radius > 0.0 else None;
}

impl player_flash(player: Player, state: CombatState, at: Vec3) -> FlashLight | None {
    if state.flash <= 0.0 {
        return None;
    }
    game = shot_game(state, selected_weapon(state));
    forward = forward_from(player.yaw, 0.0);
    weapon = selected_weapon(state).key;
    if game == "q1" {
        origin = at.sub(Vec3(z=6.0)).add(forward.scale(18.0));
        return FlashLight(
            origin=origin, color=LIGHT_WHITE, radius=200.0 + light_jitter(origin), minlight=32.0
        );
    }
    if game == "q2" {
        origin = at.sub(Vec3(z=22.0)).add(forward.scale(18.0)).add(
            right_from(player.yaw).scale(16.0)
        );
        color = Vec3(x=1.0, y=1.0);
        radius = 200.0;
        if weapon == "chaingun" {
            rounds = 1 if state.spin <= 5 else (2 if state.spin <= 10 else 3);
            color = [Vec3(x=1.0, y=0.25), Vec3(x=1.0, y=0.5), Vec3(x=1.0, y=1.0)][rounds - 1];
            radius = [200.0, 225.0, 250.0][rounds - 1];
        } elif weapon == "railgun" {
            color = Vec3(x=0.5, y=0.5, z=1.0);
        } elif weapon == "rocketlauncher" {
            color = Vec3(x=1.0, y=0.5, z=0.2);
        } elif weapon in ["grenadelauncher", "handgrenade"] {
            color = Vec3(x=1.0, y=0.5);
        } elif weapon == "bfg" {
            color = Vec3(y=1.0);
        }
        return FlashLight(
            origin=origin, color=color, radius=radius + light_jitter(origin), minlight=32.0
        );
    }
    if game == "q3" {
        colors = {
            "gauntlet": Vec3(x=0.6, y=0.6, z=1.0),
            "lightning": Vec3(x=0.6, y=0.6, z=1.0),
            "machinegun": Vec3(x=1.0, y=1.0),
            "shotgun": Vec3(x=1.0, y=1.0),
            "grenadelauncher": Vec3(x=1.0, y=0.7),
            "rocketlauncher": Vec3(x=1.0, y=0.75),
            "plasmagun": Vec3(x=0.6, y=0.6, z=1.0),
            "railgun": Vec3(x=1.0, y=0.5),
            "bfg": Vec3(x=1.0, y=0.7, z=1.0),
        };
        origin = at.add(forward_from(player.yaw, player.pitch).scale(18.0));
        return FlashLight(
            origin=origin,
            color=colors.get(weapon, LIGHT_WHITE),
            radius=300.0 + light_jitter(origin),
        );
    }
    return FlashLight(
        origin=at.add(forward_from(player.yaw, player.pitch).scale(18.0)),
        color=Vec3(x=1.0, y=0.65, z=0.25).scale(min(1.0, state.flash / 0.04)),
    );
}

impl opponent_flash(enemy: Opponent, game: str, blend: TickBlend) -> FlashLight | None {
    rig = enemy.visual;
    if isinstance(rig, PlayerRig) {
        if rig.clock - rig.flash_time >= RIG_FLASH_TIME * 2.0 {
            return None;
        }
        kits = [rig ->:Holds:->][?:WeaponKit];
        at = blend.place(enemy.tick_pose, enemy.pos);
        origin = at.add(forward_from(enemy.yaw, enemy.pitch).scale(20.0));
        return FlashLight(
            origin=origin,
            color=kits[0].light if kits else Vec3(x=1.0, y=1.0),
            radius=300.0 + light_jitter(origin),
        );
    }
    if muzzle_flash_age(enemy) < 0.0 {
        return None;
    }
    origin = enemy.flash_origin;
    if game == "q1" {
        return FlashLight(
            origin=origin, color=LIGHT_WHITE, radius=200.0 + light_jitter(origin), minlight=32.0
        );
    }
    return FlashLight(
        origin=origin, color=enemy.flash_color, radius=200.0 + light_jitter(origin), minlight=32.0
    );
}

impl powerup_light(actor: Player, game: str, eye: float, at: Vec3) -> FlashLight | None {
    powers = [power.kind for power in [actor ->:Empowered:->][?:Powerup] if power.remaining > 0.0];
    origin = at.sub(Vec3(z=eye));
    if game == "q1" and ("quad" in powers or "invulnerability" in powers) {
        return FlashLight(
            origin=origin, color=LIGHT_WHITE, radius=200.0 + light_jitter(origin, 5.0)
        );
    }
    if game == "q3" and "quad" in powers {
        return FlashLight(
            origin=origin, color=Vec3(x=0.2, y=0.2, z=1.0), radius=200.0 + light_jitter(origin, 5.0)
        );
    }
    return None;
}

impl combat_lights(
    lighting: Lighting,
    world: World,
    player: Player,
    state: CombatState,
    blend: TickBlend = TickBlend(),
) {
    game = state.game;
    lights: list[FlashLight] = [];
    viewer = blend.place(player.tick_pose, player.pos);
    flash = player_flash(player, state, viewer);
    if flash is not None {
        lights.append(flash);
    }
    glow = powerup_light(player, game, 26.0 if game == "q3" else 22.0, viewer);
    if glow is not None and player.health > 0 {
        lights.append(glow);
    }
    for blast in [world ->:HasExplosion:->][?:Explosion] {
        light = explosion_light(blast, game);
        if light is not None {
            lights.append(light);
        }
    }
    for projectile in [world ->:HasProjectile:->][?:Projectile] {
        light = missile_light(projectile, blend.place(projectile.tick_pose, projectile.pos));
        if light is not None {
            lights.append(light);
        }
    }
    for enemy in [world ->:HasOpponent:->][?:Opponent] {
        if enemy.health <= 0 {
            continue;
        }
        light = opponent_flash(enemy, game, blend);
        if light is not None {
            lights.append(light);
        }
        if isinstance(enemy.visual, PlayerRig) {
            glow = powerup_light(
                enemy, game, enemy.eye_height, blend.place(enemy.tick_pose, enemy.pos)
            );
            if glow is not None {
                lights.append(glow);
            }
        }
    }
    if len(lights) > DYNAMIC_LIGHT_LIMIT {
        order = sorted([
            (lights[i].origin.sub(viewer).length() - lights[i].radius, i)
            for i in range(len(lights))
        ]);
        lights = [lights[ranked[1]] for ranked in order[:DYNAMIC_LIGHT_LIMIT]];
    }
    if lights or lighting.dynamic {
        lighting.set_dynamic(lights);
    }
}
