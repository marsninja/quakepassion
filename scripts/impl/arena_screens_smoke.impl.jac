impl camera_at(collision: CollisionMap, middle: Vec3, start: float, reach: float) -> list[Vec3]
    | None {
    for step in range(12) {
        angle = start + float(step) * math.pi / 6.0;
        spot = middle.add(Vec3(x=math.cos(angle) * reach, y=math.sin(angle) * reach, z=16.0));
        ray = collision.trace_point(middle, spot);
        if ray.start_solid or ray.fraction < 1.0 {
            continue;
        }
        toward = middle.sub(spot);
        flat = math.sqrt(toward.x * toward.x + toward.y * toward.y);
        return [spot, Vec3(x=math.atan2(toward.y, toward.x), y=math.atan2(toward.z, flat))];
    }
    return None;
}

impl shoot(app: App, name: str) {
    for frame in range(3) {
        app.render_frame();
    }
    app.renderer.screenshot(name);
    print("CAPTURE", name);
}

impl look(
    app: App, collision: CollisionMap, middle: Vec3, start: float, reach: float, name: str
) -> bool {
    view = camera_at(collision, middle, start, reach);
    if view is None {
        return False;
    }
    app.player.pos = view[0];
    app.player.yaw = view[1].x;
    app.player.pitch = view[1].y;
    shoot(app, name);
    return True;
}

impl tick_world(app: App, player: Player, contacts: ArenaContactIndex, seconds: float) {
    world = app.world;
    level = app.level;
    dt = 1.0 / 120.0;
    contest = match_of(world);
    for tick in range(int(seconds * 120.0)) {
        world spawn PickupTick(player=player, start=player.pos, finish=player.pos, dt=dt);
        world spawn ArenaNavigationTick(collision=level.collision, index=contacts, dt=dt);
        world spawn ImmerseBots(level=level, dt=dt);
        world spawn CombatTick(
            player=player, collision=level.collision, state=app.combat, dt=dt, arena_live=True
        );
        world spawn BotTactics(
            player=player,
            collision=level.collision,
            state=app.combat,
            rules=app.combat.rules,
            dt=dt,
            level=level,
        );
        world spawn ProjectileTick(
            player=player, collision=level.collision, state=app.combat, dt=dt
        );
        world spawn TossTick(collision=level.collision, dt=dt, game=level.bsp.game);
        world spawn GibTick(collision=level.collision, dt=dt);
        world spawn ArenaNavigationTick(
            collision=level.collision, index=contacts, dt=dt, contacts=True
        );
        if contest is not None and not contest.finished {
            contest spawn MatchTick(dt=dt);
        }
        app.simulation_time += dt;
    }
}
