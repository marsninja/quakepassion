impl signatures(sequences: list[Reaction]) -> list[str] {
    seen: list[str] = [];
    result: list[str] = [];
    for sequence in sequences {
        if sequence.frames[0] in seen {
            continue;
        }
        seen.append(sequence.frames[0]);
        net = 0.0;
        total = 0.0;
        for step in sequence.steps {
            net += step;
            total += abs(step);
        }
        result.append(str(len(sequence.frames)) + ":" + str(int(net)) + ":" + str(int(total)));
    }
    return sorted(result);
}

impl sequenced(game: str, kind: str, seed: int = 1, skill: int = 1) -> Opponent {
    rule = enemy_rule(game, kind);
    assert rule is not None;
    paths: list[str] = [path for path in rule.pain_sounds];
    for sequence in rule.pains + rule.deaths + [rule.knockdown] {
        if sequence.sound and sequence.sound not in paths {
            paths.append(sequence.sound);
        }
        for event in sequence.events {
            for path in event.sounds {
                if path not in paths {
                    paths.append(path);
                }
            }
        }
    }
    if rule.death_sound {
        paths.append(rule.death_sound);
    }
    return Opponent(
        rule=rule,
        kind=kind,
        game=game,
        skill=skill,
        health=rule.health,
        max_health=rule.health,
        shot_random=1 + seed * 7919,
        pos=Vec3(z=22.01),
        grounded=True,
        speakers=[Speaker(path=path, origin=Vec3()) for path in paths],
        speaker_paths=paths,
    );
}

impl pain_drawn(game: str, kind: str, damage: int, seed: int, skill: int = 1) -> str {
    enemy = sequenced(game, kind, seed, skill);
    damage_opponent(enemy, damage);
    if enemy.pain_wait <= 0.0 {
        return "";
    }
    return enemy.rule.pains[enemy.pain_variant - 1].name;
}

impl death_drawn(game: str, kind: str, damage: int, seed: int) -> str {
    enemy = sequenced(game, kind, seed);
    enemy.health = 1;
    damage_opponent(enemy, damage);
    assert enemy.health == 0 and enemy.death_variant > 0;
    return enemy.rule.deaths[enemy.death_variant - 1].name;
}

impl tally(names: list[str]) -> dict[str, int] {
    counts: dict[str, int] = {};
    for name in names {
        counts[name] = counts.get(name, 0) + 1;
    }
    return counts;
}

impl heard(enemy: Opponent, path: str) -> int {
    for i in range(len(enemy.speaker_paths)) {
        if enemy.speaker_paths[i] == path {
            return enemy.speakers[i].requests;
        }
    }
    return 0;
}

impl strip(back: float, front: float) -> CollisionMap {
    collision = CollisionMap();
    collision.add_box(
        Vec3(x=back, y=-200.0, z=-16.0), Vec3(x=front, y=200.0, z=0.0), Vec3(), Vec3(), Vec3()
    );
    return collision;
}

impl stagger(enemy: Opponent, collision: CollisionMap, seconds: float = 100.0) -> float {
    elapsed = 0.0;
    while enemy.pain_wait > 0.000001 and elapsed < seconds - 0.000001 {
        pain_stagger(enemy, collision, 0.05);
        enemy.advance(0.05);
        enemy.pain_wait = max(0.0, enemy.pain_wait - 0.05);
        elapsed += 0.05;
    }
    return enemy.pos.x;
}

impl in_pain(game: str, kind: str, name: str, seed: int = 1) -> Opponent {
    enemy = sequenced(game, kind, seed);
    enemy.pain_variant = 1 + [sequence.name for sequence in enemy.rule.pains].index(name);
    enemy.pain_wait = pain_length(enemy);
    return enemy;
}

impl fall(world: World, body: Opponent, name: str, target: Player, seconds: float) {
    if body.health > 0 {
        world +>:HasOpponent:+> body;
        damage_opponent(body, body.health + 5);
        body.death_variant = 1 + [sequence.name for sequence in body.rule.deaths].index(name);
        select_death(body);
    }
    state = CombatState(game="q2");
    for tick in range(int(seconds * 60.0 + 0.5)) {
        world spawn CombatTick(player=target, collision=CollisionMap(), state=state, dt=1.0 / 60.0);
    }
}
