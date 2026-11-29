impl about(a: float, b: float, slack: float = 0.001) -> bool {
    return abs(a - b) < slack;
}

impl near(a: Vec3, b: Vec3, slack: float = 0.001) -> bool {
    return a.sub(b).length() < slack;
}

impl drifted -> list[Side] {
    sides = box_sides(Vec3(), Vec3(x=64.0, y=64.0, z=64.0), "wall");
    made: list[Side] = [];
    for side in sides {
        if side.plane.normal.z > 0.9 {
            leaning = Vec3(x=0.004, y=-0.003, z=1.0).normalized();
            made.append(
                Side(
                    plane=Plane3(normal=leaning, dist=64.21),
                    material=side.material,
                    mapping=side.mapping,
                ),
            );
        } else {
            made.append(side);
        }
    }
    return made;
}

impl top_of(sides: list[Side]) -> int {
    for (index, side) in enumerate(sides) {
        if side.plane.normal.z > 0.9 {
            return index;
        }
    }
    return -1;
}
