impl flare_frames(
    renderer: Renderer,
    drawing: QuakeRenderer,
    flares: FlareRenderer,
    quads: EffectQuads,
    world: World,
    level: Level,
    eye: Vec3,
    yaw: float,
    pitch: float,
    now: float,
    count: int = 8,
    block: float = 0.0,
) -> float {
    ahead = forward_from(yaw, pitch);
    for frame in range(count) {
        now += 0.05;
        renderer.begin_frame(eye, yaw, pitch);
        drawing.view_forward = ahead;
        drawing.draw(level, level.visible(world, eye, True), eye);
        if block > 0.0 {
            middle = eye.add(ahead.scale(60.0));
            renderer.cubes.add(middle.x, middle.y, middle.z, block, 60, 90, 160, 255);
            renderer.cubes.draw();
        }
        flares.draw(world, level, drawing.shown_flares, quads, eye, ahead, now);
        renderer.end_scene();
        renderer.end_frame();
    }
    return now;
}
