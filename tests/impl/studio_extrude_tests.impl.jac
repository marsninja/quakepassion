impl about(a: float, b: float, slack: float = 0.5) -> bool {
    return abs(a - b) < slack;
}

impl total(brushes: list[list[Side]]) -> float {
    sum = 0.0;
    for sides in brushes {
        sum += brush_volume(sides);
    }
    return sum;
}

impl holders(brushes: list[list[Side]], point: Vec3) -> int {
    count = 0;
    for sides in brushes {
        if brush_holds(sides, point) {
            count += 1;
        }
    }
    return count;
}
