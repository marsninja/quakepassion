impl start_sequence(enemy: Opponent, name: str, target: Vec3) -> AttackProfile {
    ensure_profiles(enemy);
    for i in range(len(enemy.profiles)) {
        if enemy.profiles[i].name == name {
            begin_attack(enemy, i, target);
            return enemy.profiles[i];
        }
    }
    raise ValueError("No attack sequence " + name);
}

impl run_sequence(world: World, enemy: Opponent, player: Player, seconds: float) {
    collision = CollisionMap();
    for i in range(int(seconds * 20.0 + 0.5)) {
        advance_attack(world, enemy, player, collision, 0.05);
    }
}

impl refire_soldier(kind: str, skill: int, seed: int = 1) -> Opponent {
    rule = enemy_rule("q2", kind);
    assert rule is not None;
    cock = Speaker(path="sound/infantry/infatck3.wav", origin=Vec3());
    return Opponent(
        rule=rule,
        game="q2",
        skill=skill,
        shot_random=seed,
        speakers=[cock],
        speaker_paths=[cock.path],
    );
}

impl expected_muzzle(enemy: Opponent, offset: Vec3) -> Vec3 {
    origin = enemy.pos.sub(Vec3(z=enemy.eye_height));
    return origin.add(forward_from(enemy.yaw, 0.0).scale(offset.x)).add(
        right_from(enemy.yaw).scale(offset.y)
    ).add(Vec3(z=offset.z));
}

impl voiced(kind: str, skill: int, seed: int, sounds: list[str]) -> Opponent {
    rule = enemy_rule("q2", kind);
    assert rule is not None;
    return Opponent(
        rule=rule,
        game="q2",
        skill=skill,
        shot_random=1 + seed * 7919,
        health=rule.health,
        max_health=rule.health,
        speakers=[Speaker(path=path, origin=Vec3()) for path in sounds],
        speaker_paths=sounds,
    );
}
