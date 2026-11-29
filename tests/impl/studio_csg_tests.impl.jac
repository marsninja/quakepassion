impl near(a: float, b: float) -> bool {
    return abs(a - b) < 0.01;
}

impl cube(low: float, high: float) -> list[Side] {
    return box_sides(Vec3(x=low, y=low, z=low), Vec3(x=high, y=high, z=high), "wall");
}
