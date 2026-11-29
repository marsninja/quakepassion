impl shoot(
    renderer: Renderer,
    drawing: QuakeRenderer,
    level: Level,
    world: World,
    eye: Vec3,
    yaw: float,
    pitch: float,
    name: str,
) {
    for frame in range(3) {
        renderer.begin_frame(eye, yaw, pitch);
        drawing.view_forward = forward_from(yaw, pitch);
        drawing.draw(level, level.visible(world, eye, False), eye);
        renderer.end_scene();
        renderer.end_frame();
    }
    renderer.screenshot(name);
}

impl overlook(level: Level, middle: Vec3, top: float) -> Vec3 | None {
    for height in [96.0, 160.0, 64.0, 256.0, 32.0] {
        for offset in [Vec3(), Vec3(x=128.0), Vec3(x=-128.0), Vec3(y=128.0), Vec3(y=-128.0)] {
            spot = Vec3(x=middle.x + offset.x, y=middle.y + offset.y, z=top + height);
            if level.collision.trace_point(spot, spot).start_solid {
                continue;
            }
            return spot;
        }
    }
    return None;
}
