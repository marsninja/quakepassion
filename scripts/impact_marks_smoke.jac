import math;

with entry {
    world = World();
    level = load_level(world, game_directory("q3"), "q3dm1", "q3");
    player = spawn_player(level);
    found = False;
    for entity in level.bsp.entities {
        if found or entity.fields.get("classname", "") != "info_player_deathmatch" {
            continue;
        }
        coords = entity.fields.get("origin", "0 0 0").split();
        player.pos = Vec3(
            x=float(coords[0]), y=float(coords[1]), z=float(coords[2]) + level.collision.eye_height
        );
        for step in range(144) {
            yaw = float(step) * math.pi / 72.0;
            ahead = forward_from(yaw, 0.0);
            hit = level.collision.trace_point(player.pos, player.pos.add(ahead.scale(400.0)));
            reach = hit.fraction * 400.0;
            if hit.fraction >= 1.0
                or reach < 100.0
                or reach > 300.0
                or hit.normal.dot(ahead) > -0.95
                or hit.model > 0
                or level.collision.surface_class(hit) != 0
            {
                continue;
            }
            broad = True;
            plane = player.pos.add(ahead.scale(reach));
            for turn in [-0.3, -0.15, 0.15, 0.3] {
                heading = forward_from(yaw + turn, 0.0);
                side = level.collision.trace_point(
                    player.pos, player.pos.add(heading.scale(600.0))
                );
                point = player.pos.add(heading.scale(side.fraction * 600.0));
                if side.fraction >= 1.0
                    or side.normal.dot(hit.normal) < 0.99
                    or abs(point.sub(plane).dot(hit.normal)) > 1.0
                {
                    broad = False;
                }
            }
            if broad {
                player.yaw = yaw;
                print("Wall", reach, "ahead of", player.pos.x, player.pos.y, player.pos.z);
                found = True;
                break;
            }
        }
    }
    assert found;
    renderer = Renderer(width=960, height=540);
    renderer.open_window();
    app = App(
        world=world, player=player, level=level, renderer=renderer, clock=Clock(), smoke=True
    );
    app.renderer.cvars.novis.assign("1");
    app.quake.upload(level);
    app.effects.upload("q3", game_directory("q3"), weapon_effects("q3"));
    state = app.combat;
    equip_player(player, state, "q3");
    player.god_mode = True;
    aim = player.yaw;
    shots = [(2, -0.28, 6), (3, -0.16, 1), (6, -0.05, 6), (7, 0.05, 1), (8, 0.16, 4), (5, 0.28, 1)];
    first = True;
    for shot in shots {
        rule = weapon_rule(state, shot[0]);
        assert rule is not None;
        player.inventory spawn AdjustInventory(kind="weapon_" + rule.key, amount=1, capacity=1);
        player.inventory spawn AdjustInventory(kind=rule.ammo, amount=50, capacity=200);
        state.weapon = shot[0];
        for i in range(shot[2]) {
            player.yaw = aim + shot[1] + float(i) * 0.008;
            player.pitch = -0.05 + float(i % 3) * 0.05;
            state.cooldown = 0.0;
            assert fire_weapon(world, player, level.collision, state);
        }
        if first {
            first = False;
            player.yaw = aim;
            player.pitch = 0.0;
            world spawn ParticleTick(dt=0.03);
            for i in range(3) {
                app.render_frame();
            }
            renderer.screenshot("qp_impact_sparks.png");
        }
    }
    player.yaw = aim;
    player.pitch = 0.0;
    for tick in range(40) {
        if not [world ->:HasProjectile:->] {
            break;
        }
        world spawn ProjectileTick(player=player, collision=level.collision, state=state, dt=0.05);
    }
    marks = [world ->:HasMark:->][?:ImpactMark];
    shaders = set([mark.shader for mark in marks]);
    print("Marks:", len(marks), sorted(shaders));
    print(
        "Impact sounds:",
        sorted(set([sound.sound for sound in [world ->:HasImpactSound:->][?:ImpactSound]])),
    );
    assert "gfx/damage/bullet_mrk" in shaders and "gfx/damage/plasma_mrk" in shaders;
    assert "gfx/damage/burn_med_mrk" in shaders and "gfx/damage/hole_lg_mrk" in shaders;
    world spawn ParticleTick(dt=1.2);
    for i in range(3) {
        app.render_frame();
    }
    renderer.screenshot("qp_impact_marks.png");
    world spawn ParticleTick(dt=3.0);
    for i in range(2) {
        app.render_frame();
    }
    renderer.screenshot("qp_impact_marks_later.png");
    world spawn ParticleTick(dt=6.5);
    assert not [world ->:HasMark:->];
    app.quake.close();
    app.effects.close();
    renderer.close();
    print("IMPACT MARKS RENDER PASS");
}
