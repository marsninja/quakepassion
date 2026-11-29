impl monster_total(world: World) -> int {
    return len([
        enemy
        for enemy in [world ->:HasOpponent:->][?:Opponent]
        if not enemy.arena
            and not enemy.rule.decoration
            and not enemy.rule.inert
            and not enemy.rule.good_guy
    ]);
}
