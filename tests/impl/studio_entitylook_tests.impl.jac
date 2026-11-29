impl close(a: Vec3, b: Vec3) -> bool {
    return a.sub(b).length() < 0.0001;
}
