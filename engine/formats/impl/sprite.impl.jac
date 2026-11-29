impl effect_game(key: str) -> str {
    for game in ["q1", "q2", "q3"] {
        if key.startswith(game + "_") {
            return game;
        }
    }
    return "q3";
}
