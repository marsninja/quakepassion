impl camera_for(
    collision: CollisionMap, target: Entity, eye_height: float, side: float
) -> list[Vec3] | None {
    middle = target.pos.sub(Vec3(z=eye_height * 0.5));
    for step in range(12) {
        angle = target.yaw + side + float(step) * math.pi / 6.0;
        for reach in [110.0, 80.0] {
            spot = middle.add(Vec3(x=math.cos(angle) * reach, y=math.sin(angle) * reach, z=14.0));
            ray = collision.trace_point(middle, spot);
            if ray.start_solid or ray.fraction < 1.0 {
                continue;
            }
            toward = middle.sub(spot);
            flat = math.sqrt(toward.x * toward.x + toward.y * toward.y);
            return [spot, Vec3(x=math.atan2(toward.y, toward.x), y=math.atan2(toward.z, flat))];
        }
    }
    return None;
}

impl capture(
    app: App, collision: CollisionMap, target: Entity, eye_height: float, side: float, name: str
) -> bool {
    view = camera_for(collision, target, eye_height, side);
    if view is None {
        return False;
    }
    app.player.pos = view[0];
    app.player.yaw = view[1].x;
    app.player.pitch = view[1].y;
    for frame in range(2) {
        app.render_frame();
    }
    app.renderer.screenshot(name);
    print("CAPTURE", name);
    return True;
}
