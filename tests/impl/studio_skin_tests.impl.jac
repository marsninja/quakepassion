impl about(a: float, b: float, slack: float = 0.001) -> bool {
    return abs(a - b) < slack;
}

impl sheet -> Mesh {
    return Mesh(
        points=[Vec3(), Vec3(x=64.0), Vec3(x=64.0, y=64.0), Vec3(y=64.0)],
        corners=[0, 1, 2, 0, 2, 3],
        uvs=[0.0, 1.0, 1.0, 1.0, 1.0, 0.0, 0.0, 0.0],
    );
}
