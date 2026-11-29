impl monster(game: str, kind: str) -> Opponent {
    rule = enemy_rule(game, kind, 0);
    assert rule is not None;
    enemy = Opponent(rule=rule, kind=kind, game=game, health=rule.health, max_health=rule.health);
    enemy.gib_rule = gib_rule(game, kind);
    return enemy;
}

impl link_models(enemy: Opponent) {
    rule = enemy.gib_rule;
    assert rule is not None;
    head = ModelResource(name="head", model=AnimatedModel(), skins=[]);
    piece = ModelResource(name="piece", model=AnimatedModel(), skins=[]);
    enemy +>:GibsInto:count=1, head=True:+> head;
    enemy +>:GibsInto:count=3:+> piece;
}
