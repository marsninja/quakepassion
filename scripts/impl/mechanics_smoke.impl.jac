impl look_at(
    renderer: Renderer,
    drawing: QuakeRenderer,
    scene: ModelScene,
    level: Level,
    world: World,
    eye: Vec3,
    target: Vec3,
    name: str,
    seconds: float,
) {
    direction = target.sub(eye);
    yaw = math.atan2(direction.y, direction.x);
    pitch = math.atan2(
        direction.z, math.sqrt(direction.x * direction.x + direction.y * direction.y)
    );
    for frame in range(3) {
        renderer.begin_frame(eye, yaw, pitch);
        drawing.draw(level, level.visible(world, eye, False), eye);
        scene.draw(world, eye, seconds);
        renderer.end_scene();
        renderer.end_frame();
    }
    renderer.screenshot(name);
}

impl viewpoint(level: Level, target: Vec3) -> Vec3 {
    for reach in [96.0, 160.0, 240.0, 320.0] {
        for offset in [
            Vec3(x=1.0, z=0.3),
            Vec3(x=-1.0, z=0.3),
            Vec3(y=1.0, z=0.3),
            Vec3(y=-1.0, z=0.3),
            Vec3(x=0.7, y=0.7, z=0.5),
            Vec3(x=-0.7, y=-0.7, z=0.5),
        ] {
            eye = target.add(offset.normalized().scale(reach));
            if level.collision.trace_point(eye, eye).start_solid {
                continue;
            }
            hit = level.collision.trace_point(eye, target);
            if hit.fraction > 0.9 {
                return eye;
            }
        }
    }
    return target.add(Vec3(z=64.0));
}
