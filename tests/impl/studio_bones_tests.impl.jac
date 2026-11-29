impl about(a: float, b: float, slack: float = 0.001) -> bool {
    return abs(a - b) < slack;
}

impl near(a: Vec3, b: Vec3, slack: float = 0.001) -> bool {
    return a.sub(b).length() < slack;
}
