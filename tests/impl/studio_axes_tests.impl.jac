impl near(one: Vec3, other: Vec3) -> bool {
    return one.sub(other).length() < 0.001;
}
