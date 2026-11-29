impl close(a: Vec3, b: Vec3) -> bool {
    return a.sub(b).length() < 0.0001;
}

impl same(a: Linear, b: Linear) -> bool {
    return close(a.x, b.x) and close(a.y, b.y) and close(a.z, b.z);
}
