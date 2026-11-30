impl percentile(values: list[float], fraction: float) -> float {
    ordered = sorted(values);
    return ordered[min(len(ordered) - 1, int(fraction * float(len(ordered))))];
}

impl profile_frames(app: App, frames: int) -> list[float] {
    times: list[float] = [];
    for i in range(frames) {
        start = float(GetTime());
        app.step();
        times.append((float(GetTime()) - start) * 1000.0);
    }
    return [percentile(times, 0.5), percentile(times, 0.9)];
}

impl profile_render(app: App, frames: int) -> float {
    times: list[float] = [];
    for i in range(frames) {
        start = float(GetTime());
        app.render_frame();
        times.append((float(GetTime()) - start) * 1000.0);
    }
    return percentile(times, 0.5);
}

impl profile_systems(app: App, ticks: int) -> list[str] {
    world = app.world;
    level = app.level;
    player = app.player;
    dt = app.physics_clock.tick_rate;
    costs: list[str] = [];
    for name in [
        "TrainTick",
        "DoorTick",
        "RotatorTick",
        "CombatTick",
        "MonsterJumpTick",
        "TargetTick",
        "TeleportMonsters",
        "PatrolTick",
        "ThinkPass",
    ] {
        if name == "MonsterJumpTick" and level.bsp.game == "q3" {
            continue;
        }
        start = float(GetTime());
        for i in range(ticks) {
            if name == "TrainTick" {
                world spawn TrainTick(
                    bsp=level.bsp, collision=level.collision, dt=dt, player=player
                );
            } elif name == "DoorTick" {
                world spawn DoorTick(
                    bsp=level.bsp,
                    collision=level.collision,
                    player_origin=player.pos.sub(Vec3(z=level.collision.eye_height)),
                    dt=dt,
                    touching=True,
                    player=player,
                );
            } elif name == "RotatorTick" {
                world spawn RotatorTick(
                    bsp=level.bsp, collision=level.collision, dt=dt, player=player
                );
            } elif name == "CombatTick" {
                world spawn CombatTick(
                    player=player,
                    collision=level.collision,
                    state=app.combat,
                    dt=dt,
                    liquids=level.liquid_probe(),
                );
            } elif name == "MonsterJumpTick" {
                world spawn MonsterJumpTick();
            } elif name == "TargetTick" {
                world spawn TargetTick(
                    player=player, collision=level.collision, state=app.combat, dt=dt
                );
            } elif name == "TeleportMonsters" {
                world spawn TeleportMonsters(
                    collision=level.collision,
                    dt=dt,
                    player=player,
                    player_height=level.collision.eye_height,
                    tally=app.combat,
                );
            } elif name == "PatrolTick" {
                world spawn PatrolTick(dt=dt);
            } else {
                world spawn ThinkPass(dt=app.clock.tick_rate);
            }
        }
        cost = (float(GetTime()) - start) * 1000.0 / float(ticks);
        costs.append(name + "=" + str(round(cost, 3)));
    }
    return costs;
}

impl roster(world: World) -> str {
    monsters = [enemy for enemy in [world ->:HasOpponent:->][?:Opponent]];
    live = [enemy for enemy in monsters if enemy.health > 0 and not enemy.dormant];
    alert = [enemy for enemy in live if enemy.alert > 0.0];
    return "monsters "
        + str(len(live))
        + "/"
        + str(len(monsters))
        + " alert "
        + str(len(alert))
        + " doors "
        + str(len([world ->:HasDoor:->][?:Door]))
        + " trains "
        + str(len([world ->:HasTrain:->][?:Train]))
        + " rotators "
        + str(len([world ->:HasRotator:->][?:Rotator]));
}

impl run_profile_maps(args: list[str]) {
    frames = int(os.getenv("QP_PROFILE_FRAMES", "120"));
    ticks = int(os.getenv("QP_PROFILE_TICKS", "60"));
    renderer = Renderer();
    renderer.open_window();
    app = App(
        world=World(),
        player=Player(),
        renderer=renderer,
        clock=Clock(),
        save_path=".jac/profile-campaign-save.txt",
        smoke=True,
    );
    app.host.overlay.assign("0");
    for spec in os.getenv("QP_PROFILE_MAPS", PROFILE_DEFAULT_MAPS).split(",") {
        parts = spec.strip().split(":");
        game = parts[0];
        name = parts[1];
        app.smoke = True;
        app.load_destination(game, name);
        if not app.level.active or app.menu.opened {
            print("PROFILE FAIL", game, name, app.menu.message);
            app.menu.opened = False;
            continue;
        }
        if not app.audio.ready {
            app.audio.open(game, game_directory(game));
        }
        app.audio.volume.assign("0");
        app.smoke = False;
        app.walking = True;
        app.player.god_mode = True;
        app.skip_time = True;
        for mode in ["idle", "awake"] {
            if mode == "awake" {
                for enemy in [app.world ->:HasOpponent:->][?:Opponent] {
                    if enemy.health > 0
                        and not enemy.dormant
                        and enemy.pos.sub(app.player.pos).length() < 1500.0
                    {
                        enemy.alert = 8.0;
                        enemy.last_seen = app.player.pos.add(Vec3());
                        enemy.last_seen_height = app.level.collision.eye_height;
                    }
                }
            }
            for i in range(30) {
                app.step();
            }
            summary = roster(app.world);
            stats = profile_frames(app, frames);
            drawing = profile_render(app, 30);
            systems = profile_systems(app, ticks);
            print(
                "PROFILE",
                game + ":" + name,
                mode,
                "frame_ms median",
                round(stats[0], 2),
                "p90",
                round(stats[1], 2),
                "render",
                round(drawing, 2),
                "|",
                summary,
            );
            print("PROFILE", game + ":" + name, mode, "tick_ms", " ".join(systems));
        }
    }
    app.audio.close();
    app.models.close();
    app.effects.close();
    app.viewweapon.close();
    app.quake.close();
    renderer.close();
}
