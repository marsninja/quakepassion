impl family_tone(game: str, family: str) -> list[float] {
    return FAMILY_TONES.get(game, {}).get(family, []);
}
