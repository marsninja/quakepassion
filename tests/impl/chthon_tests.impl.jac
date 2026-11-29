impl ChthonFixture.setup(skill: int = 1) {
    rule = enemy_rule("q1", "monster_boss");
    assert rule is not None;
    self.boss = Opponent(rule=rule, health=3, max_health=3, dormant=True, skill=skill);
    self.world +>:HasOpponent:+> self.boss;
    self.world +>:HasSignal:+> self.boss.activation;
    for path in [rule.sight_sound, rule.death_sound, rule.attack_sound]
        + rule.pain_sounds
        + rule.sounds {
        register_speaker(self.world, self.boss, path);
    }
    self.event.speaker = self.power;
    self.world +>:HasLightning:+> self.event;
    self.world +>:HasSignal:+> self.event.activation;
    for model in [1, 2] {
        door = Door(
            model=model,
            trigger=AABB(mins=Vec3(), maxs=Vec3()),
            travel=Vec3(z=100.0),
            speed=100.0,
            hold_time=3.0,
        );
        self.doors.append(door);
        self.world +>:HasDoor:+> door;
        self.event +>:Electrode:+> door;
    }
}

impl ChthonFixture.tick(dt: float = 0.01) {
    self.world spawn ChthonTick(player=self.player, state=self.state, dt=dt);
}

impl ChthonFixture.heard(path: str) -> int {
    for i in range(len(self.boss.speaker_paths)) {
        if self.boss.speaker_paths[i] == path {
            return self.boss.speakers[i].requests;
        }
    }
    return -1;
}
