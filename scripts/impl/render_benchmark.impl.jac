impl median_of(values: list[float]) -> float {
    ordered = sorted(values);
    return ordered[len(ordered) // 2] if ordered else 0.0;
}

impl combat_effects(app: App, game: str, i: int) {
    world = app.world;
    eye = app.player.pos;
    ahead = forward_from(app.player.yaw, 0.0);
    side = right_from(app.player.yaw);
    hit = app.level.collision.trace_point(eye, eye.add(ahead.scale(2048.0)));
    if hit.fraction >= 1.0 or hit.start_solid {
        return;
    }
    point = hit.end;
    normal = hit.normal;
    muzzle = eye.add(side.scale(8.0)).sub(Vec3(z=10.0));
    impact_spray(world, point, normal, blood=i % 2 == 0);
    if game == "q3" and i % 2 == 0 {
        shaders = [
            "gfx/damage/bullet_mrk",
            "gfx/damage/burn_med_mrk",
            "gfx/damage/hole_lg_mrk",
            "gfx/damage/plasma_mrk",
        ];
        pick = (i // 2) % 4;
        impact_mark(
            world, shaders[pick], point, normal, [8.0, 32.0, 12.0, 16.0][pick], alpha_fade=pick == 3
        );
    }
    if i % 6 == 0 {
        kinds = {
            "q1": ["q1_explosion"],
            "q2": ["q2_explosion", "q2_grenade_explosion"],
            "q3": [
                "q3_rocket_explosion",
                "q3_grenade_explosion",
                "q3_plasma_explosion",
                "q3_bfg_explosion",
            ],
        }.get(game, ["blast"]);
        explode(world, point.add(normal.scale(16.0)), kinds[(i // 6) % len(kinds)]);
    }
    if game == "q1" and i % 3 == 0 {
        beam_trail(world, muzzle, point, "player_lightning");
    }
    if game == "q2" and i % 10 == 0 {
        rail_trail(world, muzzle, point, "q2_rail");
    }
    if game == "q3" {
        if i % 10 == 0 {
            rail_trail(world, muzzle, point, "q3_rail");
        }
        if i % 3 == 0 {
            beam_trail(world, muzzle, point, "lightning");
        }
    }
    if i % 8 == 0 {
        effect = {"q1": "q1_rocket", "q2": "q2_bfg", "q3": "q3_plasma"}.get(game, "");
        world +>:HasProjectile:+> Projectile(
            pos=eye.add(ahead.scale(48.0)),
            velocity=ahead.scale(600.0),
            damage=0,
            effect=effect,
            remaining=3.0,
        );
    }
}
