impl about(a: float, b: float, slack: float = 0.0001) -> bool {
    return abs(a - b) < slack;
}
