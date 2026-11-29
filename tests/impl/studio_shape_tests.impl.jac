impl near(a: float, b: float, slack: float = 0.5) -> bool {
    return abs(a - b) < slack;
}

impl room -> list[Vec3] {
    return [Vec3(), Vec3(x=128.0, y=128.0, z=64.0)];
}

impl reach(brushes: list[list[Side]]) -> list[Vec3] {
    low = Vec3(x=100000.0, y=100000.0, z=100000.0);
    high = Vec3(x=-100000.0, y=-100000.0, z=-100000.0);
    for brush in brushes {
        box = windings_bounds(brush_windings(brush));
        if box is not None {
            low = Vec3(x=min(low.x, box[0].x), y=min(low.y, box[0].y), z=min(low.z, box[0].z));
            high = Vec3(x=max(high.x, box[1].x), y=max(high.y, box[1].y), z=max(high.z, box[1].z));
        }
    }
    return [low, high];
}

impl total(brushes: list[list[Side]]) -> float {
    volume = 0.0;
    for brush in brushes {
        volume += brush_volume(brush);
    }
    return volume;
}
