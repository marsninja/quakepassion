impl look_at(
    renderer: Renderer,
    drawing: QuakeRenderer,
    scene: ModelScene,
    level: Level,
    world: World,
    eye: Vec3,
    target: Vec3,
    name: str,
) {
    direction = target.sub(eye);
    yaw = math.atan2(direction.y, direction.x);
    pitch = math.atan2(
        direction.z, math.sqrt(direction.x * direction.x + direction.y * direction.y)
    );
    for frame in range(3) {
        renderer.begin_frame(eye, yaw, pitch);
        drawing.draw(level, level.visible(world, eye, False), eye);
        scene.draw(world, eye, 1.0);
        renderer.end_scene();
        renderer.end_frame();
    }
    renderer.screenshot(name);
}

impl firing_spot(level: Level, breach: Turret) -> Vec3 | None {
    ahead = turret_axes(0.0, breach.yaw)[0];
    muzzle = breach.pivot.add(ahead.scale(breach.muzzle.x));
    for reach in [320.0, 256.0, 192.0, 400.0, 480.0] {
        for side in [0.0, 30.0, -30.0, 60.0, -60.0] {
            heading = turret_axes(0.0, breach.yaw + side)[0];
            spot = muzzle.add(heading.scale(reach));
            if level.collision.trace_point(spot, spot).start_solid {
                continue;
            }
            if level.collision.trace_point(muzzle, spot).fraction == 1.0 {
                return spot;
            }
        }
    }
    return None;
}
