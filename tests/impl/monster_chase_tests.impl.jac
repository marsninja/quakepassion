impl chase_floor -> CollisionMap {
    collision = CollisionMap();
    collision.add_box(
        Vec3(x=-4000.0, y=-4000.0, z=-64.0), Vec3(x=4000.0, y=4000.0, z=0.0), Vec3(), Vec3(), Vec3()
    );
    return collision;
}

impl chaser(game: str, kind: str, pos: Vec3) -> Opponent {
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
        attack_wait=1000.0,
        animation=list(range(len(rule.run.frames))),
    );
}

impl chase(
    world: World, player: Player, collision: CollisionMap, state: CombatState, seconds: float
) {
    for tick in range(int(seconds * 120.0)) {
        world spawn CombatTick(player=player, collision=collision, state=state, dt=1.0 / 120.0);
    }
}

impl charge_with(enemy: Opponent, name: str, target: Vec3) {
    ensure_profiles(enemy);
    for i in range(len(enemy.profiles)) {
        if enemy.profiles[i].name == name {
            begin_attack(enemy, i, target);
            return;
        }
    }
    raise ValueError("No attack sequence " + name);
}

impl charge_on(
    enemy: Opponent,
    player: Player,
    collision: CollisionMap,
    seconds: float,
    field: StepField | None = None,
) {
    for slice in range(int(seconds * 20.0 + 0.5)) {
        attack_charge(enemy, player, collision, 0.05, field);
        enemy.advance(0.05);
        enemy.attack_clock += 0.05;
    }
}
