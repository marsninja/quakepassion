impl about(a: float, b: float, slack: float = 0.01) -> bool {
    return abs(a - b) < slack;
}
