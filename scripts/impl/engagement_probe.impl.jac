impl probe_spot(level: Level, origin: Vec3, reach: float) -> Vec3 | None {
    for offset in [
        Vec3(x=1.0),
        Vec3(x=-1.0),
        Vec3(y=1.0),
        Vec3(y=-1.0),
        Vec3(x=0.7, y=0.7),
        Vec3(x=-0.7, y=-0.7),
        Vec3(x=0.7, y=-0.7),
        Vec3(x=-0.7, y=0.7),
    ] {
        spot = origin.add(offset.scale(reach));
        if level.collision.trace_point(spot, spot).start_solid {
            continue;
        }
        if level.collision.trace_point(origin, spot).fraction < 1.0 {
            continue;
        }
        floor = level.collision.trace_point(spot, spot.sub(Vec3(z=200.0)));
        if floor.fraction == 1.0 {
            continue;
        }
        return spot;
    }
    return None;
}
