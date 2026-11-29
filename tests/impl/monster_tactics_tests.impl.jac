impl floored_map -> CollisionMap {
    collision = CollisionMap();
    collision.add_box(
        Vec3(x=-4000.0, y=-4000.0, z=-16.0), Vec3(x=4000.0, y=4000.0, z=0.0), Vec3(), Vec3(), Vec3()
    );
    return collision;
}

impl tactics_monster(game: str, kind: str, pos: Vec3) -> Opponent {
    rule = enemy_rule(game, kind, 0);
    assert rule is not None;
    return Opponent(
        rule=rule,
        kind=kind,
        game=game,
        pos=pos,
        health=rule.health,
        max_health=rule.health,
        grounded=True,
    );
}
