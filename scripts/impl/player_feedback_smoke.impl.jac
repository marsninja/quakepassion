impl pf_face_open(app: App) -> Vec3 {
    player = app.player;
    best = 0.0;
    best_yaw = player.yaw;
    for i in range(16) {
        yaw = float(i) * math.pi / 8.0;
        ahead = forward_from(yaw, -0.15);
        wall = app.level.collision.trace_point(player.pos, player.pos.add(ahead.scale(700.0)));
        reach = wall.fraction * 700.0;
        if reach > best and reach < 650.0 {
            best = reach;
            best_yaw = yaw;
        }
    }
    player.yaw = best_yaw;
    player.pitch = -0.15;
    ahead = forward_from(player.yaw, player.pitch);
    return player.pos.add(ahead.scale(max(80.0, min(best - 24.0, 220.0))));
}

impl pf_frames(app: App, dt: float, count: int) {
    for i in range(count) {
        app.world spawn ParticleTick(dt=dt);
        app.frame_dt = dt;
        app.render_frame();
    }
}
