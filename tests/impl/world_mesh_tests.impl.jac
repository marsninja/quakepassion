impl spans_are(spans: list[IndexSpan], expected: list[list[int]]) -> bool {
    if len(spans) != len(expected) {
        return False;
    }
    for i in range(len(spans)) {
        if spans[i].chunk != expected[i][0]
            or spans[i].first != expected[i][1]
            or spans[i].count != expected[i][2]
        {
            return False;
        }
    }
    return True;
}

impl square(x: float) -> Face {
    return Face(
        vertices=[Vec3(x=x), Vec3(x=x, y=16.0), Vec3(x=x, y=16.0, z=16.0), Vec3(x=x, z=16.0)],
        uv=[0.0, 0.0, 1.0, 0.0, 1.0, 1.0, 0.0, 1.0],
    );
}

impl pivoted(points: list[Vec3], order: list[int], forward: Vec3) -> list[Vec3] {
    shape = sprite_quad(points, order);
    middle = points[0].add(points[1]).add(points[2]).add(points[3]).scale(0.25);
    moved: list[Vec3] = [];
    for i in range(4) {
        partner = points[shape.partners[i]];
        end = points[i].add(partner).scale(0.5);
        other = middle.scale(2.0).sub(end);
        major = other.sub(end) if shape.codes[i] < 2 else end.sub(other);
        minor = major.cross(forward).normalized();
        half = points[i].sub(partner).length() * 0.5;
        moved.append(end.add(minor.scale(half if shape.codes[i] % 2 == 0 else -half)));
    }
    return moved;
}
