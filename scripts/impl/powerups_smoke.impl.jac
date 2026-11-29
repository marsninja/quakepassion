impl special(kind: str) -> bool {
    return kind == "powerup"
        or kind.startswith("powerup_")
        or kind.startswith("holdable_")
        or kind in ["power_screen", "power_shield", "adrenaline", "bandolier", "pack"];
}

impl view_point(level: Level, item: Pickup) -> list[Vec3] {
    for offset in [
        Vec3(x=80.0, z=60.0),
        Vec3(x=-80.0, z=60.0),
        Vec3(y=80.0, z=60.0),
        Vec3(y=-80.0, z=60.0),
        Vec3(z=80.0),
    ] {
        position = item.pos.add(offset);
        origin = position.sub(Vec3(z=level.collision.eye_height));
        query = level.collision.trace(origin, item.pos.add(Vec3(z=16.0)));
        if not query.start_solid and query.fraction > 0.99 {
            return [position];
        }
    }
    return [];
}
