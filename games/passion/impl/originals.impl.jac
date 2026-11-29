impl all_originals -> list[str] {
    return ["q1:" + name for name in ORIGINALS_Q1]
        + ["q2:" + name for name in ORIGINALS_Q2]
        + ["q3:" + name for name in ORIGINALS_Q3];
}

impl originals_of(games: list[str]) -> list[str] {
    return [spec for spec in all_originals() if spec.split(":")[0] in games];
}
