impl hull_look(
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
    renderer.screenshot(".jac/screenshots/hulls/" + name);
    print("HULL SHOT", name);
}

impl hull_view(level: Level, focus: Vec3, reach: float, lift: float) -> Vec3 {
    best = focus.add(Vec3(z=lift));
    for step in range(16) {
        angle = float(step) * math.pi / 8.0;
        spot = focus.add(Vec3(x=math.cos(angle) * reach, y=math.sin(angle) * reach, z=lift));
        if level.collision.trace_point(spot, spot).start_solid {
            continue;
        }
        if level.collision.trace_point(spot, focus.add(Vec3(z=40.0))).fraction == 1.0 {
            return spot;
        }
    }
    return best;
}
