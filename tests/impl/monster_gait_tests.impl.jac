impl gait_floor -> CollisionMap {
    collision = CollisionMap();
    collision.add_box(
        Vec3(x=-4000.0, y=-4000.0, z=-64.0), Vec3(x=4000.0, y=4000.0, z=0.0), Vec3(), Vec3(), Vec3()
    );
    collision.reindex();
    return collision;
}

impl gaited(game: str, kind: str) -> Opponent {
    rule = enemy_rule(game, kind);
    assert rule is not None;
    return Opponent(
        rule=rule,
        game=game,
        kind=kind,
        health=rule.health,
        animation=list(range(len(rule.run.frames))),
        walk_animation=list(range(len(rule.walk.frames))),
    );
}

impl turning_fight(game: str, kind: str) -> tuple[World, Opponent, Player, CombatState] {
    world = World();
    player = Player(pos=Vec3(x=-200.0, z=22.0), health=100000, god_mode=True);
    enemy = gaited(game, kind);
    enemy.pos = Vec3(z=22.0);
    enemy.grounded = True;
    enemy.alert = 8.0;
    enemy.sighted = True;
    enemy.attack_wait = 0.0;
    enemy.last_seen = player.pos;
    world +>:HasOpponent:+> enemy;
    return (world, enemy, player, CombatState(game=game));
}
