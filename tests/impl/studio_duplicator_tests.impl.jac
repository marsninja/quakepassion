impl near(a: float, b: float, slack: float = 0.05) -> bool {
    return abs(a - b) < slack;
}

impl post -> list[list[Side]] {
    return [box_sides(Vec3(x=56.0, y=-8.0, z=0.0), Vec3(x=72.0, y=8.0, z=64.0), "wood")];
}

impl middle_of(sides: list[Side]) -> Vec3 {
    box = windings_bounds(brush_windings(sides));
    return box[0].add(box[1]).scale(0.5) if box is not None else Vec3();
}
