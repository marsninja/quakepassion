impl covered(pattern: str, grain: int, wide: int, tall: int) -> int {
    count = 0;
    for y in range(tall) {
        for x in range(wide) {
            if pattern_covers(pattern, x, y, grain) {
                count += 1;
            }
        }
    }
    return count;
}
