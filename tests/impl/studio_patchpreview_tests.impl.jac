impl arch -> list[Vec3] {
    points: list[Vec3] = [];
    for y in [0.0, 64.0, 128.0] {
        for (x, z) in [(0.0, 0.0), (64.0, 128.0), (128.0, 0.0)] {
            points.append(Vec3(x=x, y=y, z=z));
        }
    }
    return points;
}
