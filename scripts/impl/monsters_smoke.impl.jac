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

impl open_spot(level: Level, origin: Vec3, reach: float, floored: bool = False) -> Vec3 | None {
    for offset in [
        Vec3(x=1.0),
        Vec3(x=-1.0),
        Vec3(y=1.0),
        Vec3(y=-1.0),
        Vec3(x=0.7, y=0.7),
        Vec3(x=-0.7, y=-0.7),
    ] {
        spot = origin.add(offset.scale(reach));
        if level.collision.trace_point(spot, spot).start_solid {
            continue;
        }
        if floored and level.collision.trace_point(spot, spot.sub(Vec3(z=86.0))).fraction == 1.0 {
            continue;
        }
        if level.collision.trace_point(origin, spot).fraction == 1.0 {
            return spot;
        }
    }
    return None;
}
