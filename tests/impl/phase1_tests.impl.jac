impl make_area(name: str, x0: float, x1: float) -> Area {
    return Area(
        name=name, bounds=AABB(mins=Vec3(x=x0, y=0.0, z=0.0), maxs=Vec3(x=x1, y=256.0, z=128.0))
    );
}

impl door_rect(x: float) -> AABB {
    return AABB(mins=Vec3(x=x - 6.0, y=96.0, z=0.0), maxs=Vec3(x=x + 6.0, y=160.0, z=96.0));
}
