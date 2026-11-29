impl tile(x0: float, y0: float, x1: float, y1: float, z: float = 0.0) -> list[Vec3] {
    return [
        Vec3(x=x0, y=y0, z=z),
        Vec3(x=x1, y=y0, z=z),
        Vec3(x=x1, y=y1, z=z),
        Vec3(x=x0, y=y1, z=z),
    ];
}
