impl roster_world(game: str, kinds: list[str]) -> World {
    world = World();
    for kind in kinds {
        rule = enemy_rule(game, kind);
        assert rule is not None;
        world +>:HasOpponent:+> Opponent(
            rule=rule, health=rule.health, max_health=rule.health, game=game
        );
    }
    return world;
}
