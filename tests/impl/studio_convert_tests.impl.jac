impl near(a: float, b: float) -> bool {
    return abs(a - b) < 0.01;
}

impl sealed_room -> list[list[Side]] {
    return [
        box_sides(Vec3(x=-144.0, y=-144.0, z=-16.0), Vec3(x=144.0, y=144.0, z=0.0), "floor"),
        box_sides(Vec3(x=-144.0, y=-144.0, z=128.0), Vec3(x=144.0, y=144.0, z=144.0), "roof"),
        box_sides(Vec3(x=-144.0, y=-144.0, z=0.0), Vec3(x=-128.0, y=144.0, z=128.0), "wall"),
        box_sides(Vec3(x=128.0, y=-144.0, z=0.0), Vec3(x=144.0, y=144.0, z=128.0), "wall"),
        box_sides(Vec3(x=-128.0, y=-144.0, z=0.0), Vec3(x=128.0, y=-128.0, z=128.0), "wall"),
        box_sides(Vec3(x=-128.0, y=128.0, z=0.0), Vec3(x=128.0, y=144.0, z=128.0), "wall"),
    ];
}
