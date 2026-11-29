impl monster(game: str, kind: str, pos: Vec3) -> Opponent {
    rule = enemy_rule(game, kind, 0);
    assert rule is not None;
    return Opponent(
        rule=rule, kind=kind, game=game, pos=pos, health=rule.health, max_health=rule.health
    );
}
