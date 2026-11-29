impl close(a: Vec3, b: Vec3) -> bool {
    return a.sub(b).length() < 0.0001;
}

impl sheet -> Mesh {
    return Mesh(
        points=[Vec3(), Vec3(x=32.0), Vec3(x=32.0, y=32.0), Vec3(y=32.0)],
        corners=[0, 1, 2, 0, 2, 3],
        uvs=[0.0, 0.0, 1.0, 0.0, 1.0, 1.0, 0.0, 1.0],
    );
}
