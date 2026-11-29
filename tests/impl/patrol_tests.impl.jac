impl floor -> CollisionMap {
    collision = CollisionMap();
    collision.add_box(
        Vec3(x=-2000.0, y=-2000.0, z=-64.0), Vec3(x=2000.0, y=2000.0, z=0.0), Vec3(), Vec3(), Vec3()
    );
    collision.reindex();
    return collision;
}

impl monster(game: str, kind: str, pos: Vec3) -> Opponent {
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
        walk_animation=list(range(len(rule.walk.frames))),
    );
}

impl corner(world: World, entity: int, name: str, origin: Vec3, hold: float = 0.0) -> TrackPoint {
    point = TrackPoint(
        entity=entity,
        name=name,
        origin=origin,
        hold_time=hold,
        activation=Signal(entities=[entity]),
    );
    world +>:HasTrack:+> point;
    return point;
}

impl run(
    world: World, player: Player, collision: CollisionMap, state: CombatState, seconds: float
) {
    for tick in range(int(seconds * 60.0)) {
        world spawn PatrolTick(dt=1.0 / 60.0);
        world spawn CombatTick(player=player, collision=collision, state=state, dt=1.0 / 60.0);
    }
}
