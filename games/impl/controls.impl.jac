impl control_actions(game: str) -> list[tuple[str, str]] {
    return GAME_CONTROL_ACTIONS.get(game, GAME_CONTROL_ACTIONS["q1"]) + ENGINE_CONTROL_ACTIONS;
}

impl binding_layer(game: str, has_default: bool) -> str {
    if not has_default {
        return FALLBACK_BINDINGS;
    }
    return GAME_BINDING_LAYERS.get(game, "");
}
