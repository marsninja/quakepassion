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
