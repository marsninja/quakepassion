impl close(a: Vec3 | None, b: Vec3) -> bool {
    return a is not None and a.sub(b).length() < 0.0001;
}
