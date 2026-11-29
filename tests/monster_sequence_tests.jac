glob ORIGINAL_SEQUENCES: dict[str, list[list[str]]] = {
    "q1:monster_army": [["6:-1:1", "13:21:25", "14:20:24"], ["10:0:0", "11:-29:29"]],
    "q1:monster_dog": [["6:0:0", "16:-44:44"], ["9:0:0", "9:0:0"]],
    "q1:monster_knight": [["3:0:0", "11:21:21"], ["10:0:0", "11:0:0"]],
    "q1:monster_hell_knight": [["5:0:0"], ["9:0:0", "12:46:46"]],
    "q1:monster_enforcer": [["4:0:0", "5:0:0", "8:0:0", "19:4:8"], ["11:0:0", "14:34:34"]],
    "q1:monster_ogre": [
        ["3:0:0", "5:0:0", "6:0:0", "15:-23:23", "16:-23:23"],
        ["10:41:41", "14:0:0"],
    ],
    "q1:monster_wizard": [["4:0:0"], ["8:0:0"]],
    "q1:monster_demon1": [["6:0:0"], ["9:0:0"]],
    "q1:monster_shambler": [["6:0:0"], ["11:0:0"]],
    "q1:monster_zombie": [["12:-1:9", "13:-1:1", "18:-2:6", "28:-17:19"], []],
    "q1:monster_shalrath": [["5:0:0"], ["7:0:0"]],
    "q1:monster_fish": [["9:-48:48"], ["21:0:0"]],
    "q2:monster_soldier_light": [
        ["5:3:9", "7:-1:27", "17:9:45", "18:10:42"],
        ["10:0:0", "24:-15:15", "35:-15:15", "36:-35:35", "45:-15:15", "53:0:0"],
    ],
    "q2:monster_infantry": [["10:0:18", "10:0:20"], ["9:-31:31", "20:14:50", "25:-16:68"]],
    "q2:monster_berserk": [["4:0:0", "20:0:0"], ["8:0:0", "13:0:0"]],
    "q2:monster_gladiator": [["6:0:0", "7:0:0"], ["22:0:0"]],
    "q2:monster_chick": [["5:0:0", "5:0:0", "21:9:69"], ["12:8:22", "23:37:83"]],
    "q2:monster_gunner": [["5:0:6", "8:0:38", "18:0:20"], ["11:-1:29"]],
    "q2:monster_brain": [["6:0:12", "8:0:8", "21:0:30"], ["5:9:9", "18:7:11"]],
    "q2:monster_medic": [["8:0:0", "15:0:0"], ["30:0:0"]],
    "q2:monster_mutant": [["5:0:22", "6:0:52", "11:0:44"], ["9:0:0", "10:0:0"]],
    "q2:monster_parasite": [["11:9:35"], ["7:0:0"]],
    "q2:monster_flyer": [["4:0:0", "4:0:0", "9:0:0"], []],
    "q2:monster_floater": [["7:0:0", "8:0:0"], []],
    "q2:monster_hover": [["9:0:0", "12:0:0", "28:11:61"], ["11:9:29"]],
    "q2:monster_flipper": [["5:0:0", "5:0:0"], ["56:0:0"]],
    "q2:monster_tank": [["4:0:0", "5:0:0", "16:0:14"], ["32:-48:76"]],
    "q2:monster_supertank": [["4:0:0", "4:0:0", "4:0:0"], ["24:0:0"]],
    "q2:monster_boss2": [["4:0:0", "18:0:0"], ["49:0:0"]],
    "q2:monster_jorg": [["3:0:0", "3:0:0", "25:1:137"], ["50:0:0"]],
    "q2:monster_makron": [["4:0:0", "4:0:0", "27:0:0"], ["95:9:215"]],
};
def signatures(sequences: list[Reaction]) -> list[str];
def sequenced(game: str, kind: str, seed: int = 1, skill: int = 1) -> Opponent;
def pain_drawn(game: str, kind: str, damage: int, seed: int, skill: int = 1) -> str;
def death_drawn(game: str, kind: str, damage: int, seed: int) -> str;
def tally(names: list[str]) -> dict[str, int];
def heard(enemy: Opponent, path: str) -> int;
def strip(back: float, front: float) -> CollisionMap;
def stagger(enemy: Opponent, collision: CollisionMap, seconds: float = 100.0) -> float;

test "every monster's pain and death tables match the originals" {
    for (key, expected) in ORIGINAL_SEQUENCES.items() {
        game = key.split(":")[0];
        kinds = [key.split(":")[1]];
        if kinds[0] == "monster_soldier_light" {
            kinds = kinds + ["monster_soldier", "monster_soldier_ss"];
        } elif kinds[0] == "monster_tank" {
            kinds.append("monster_tank_commander");
        } elif kinds[0] == "monster_ogre" {
            kinds.append("monster_ogre_marksman");
        }
        for kind in kinds {
            rule = enemy_rule(game, kind);
            assert rule is not None;
            assert signatures(rule.pains) == sorted(expected[0]), kind
                + " pains "
                + str(signatures(rule.pains));
            assert signatures(rule.deaths) == sorted(expected[1]), kind
                + " deaths "
                + str(signatures(rule.deaths));
            for sequence in rule.pains + rule.deaths {
                assert not sequence.steps or len(sequence.steps) == len(sequence.frames), kind
                    + ":"
                    + sequence.name;
            }
        }
    }
    zombie = enemy_rule("q1", "monster_zombie");
    assert zombie is not None;
    assert len(zombie.knockdown.frames) == 30 and len(zombie.knockdown.steps) == 30;
    assert sum(zombie.knockdown.steps) == -15.0;
    assert zombie.knockdown.hold_frame == 10 and zombie.knockdown.hold_time == 5.0;
    stands = enemy_rule("q2", "misc_insane");
    crawls = enemy_rule("q2", "misc_insane", 4);
    assert stands is not None and crawls is not None;
    assert len(stands.pains[0].frames) == 11 and len(stands.deaths[0].frames) == 17;
    assert len(crawls.pains[0].frames) == 9 and len(crawls.deaths[0].frames) == 7;
    for (key, expected) in ORIGINAL_SEQUENCES.items() {
        rule = enemy_rule(key.split(":")[0], key.split(":")[1]);
        assert rule is not None;
        airborne = [sequence.name for sequence in rule.pains if sequence.airborne];
        if key == "q2:monster_soldier_light" {
            assert airborne == ["pain4"];
        } elif key == "q2:monster_gladiator" {
            assert airborne == ["pain_air"];
        } else {
            assert not airborne, key;
        }
    }
}

test "pain sequences are drawn by damage where the originals do" {
    for row in [
        ("monster_chick", 10, "pain1"),
        ("monster_chick", 11, "pain2"),
        ("monster_chick", 25, "pain2"),
        ("monster_chick", 26, "pain3"),
        ("monster_gunner", 10, "pain3"),
        ("monster_gunner", 25, "pain2"),
        ("monster_gunner", 26, "pain1"),
        ("monster_tank", 31, "pain2"),
        ("monster_tank", 60, "pain2"),
        ("monster_tank", 61, "pain3"),
        ("monster_supertank", 26, "pain3"),
        ("monster_boss2", 30, "pain_heavy"),
        ("monster_jorg", 51, "pain2"),
        ("monster_jorg", 100, "pain2"),
        ("monster_makron", 41, "pain5"),
        ("monster_makron", 110, "pain5"),
        ("monster_hover", 26, "pain1"),
    ] {
        for seed in range(6) {
            assert pain_drawn("q2", row[0], row[1], seed) == row[2], row[0] + " " + str(row[1]);
        }
    }
    assert pain_drawn("q2", "monster_tank", 10, 1) == "";
    light = tally([pain_drawn("q2", "monster_tank", 30, seed) for seed in range(300)]);
    assert sorted(light.keys()) == ["", "pain1"] and light["pain1"] > 30 and light["pain1"] < 90;
    for ranged in [
        ("monster_supertank", 10, "pain1", 200, 270),
        ("monster_supertank", 25, "pain2", 200, 270),
        ("monster_makron", 25, "pain4", 200, 270),
        ("monster_jorg", 40, "pain1", 80, 160),
    ] {
        counts = tally([pain_drawn("q2", ranged[0], ranged[1], seed) for seed in range(300)]);
        assert sorted(counts.keys()) == ["", ranged[2]], ranged[0];
        assert counts[ranged[2]] > ranged[3] and counts[ranged[2]] < ranged[4], ranged[0]
            + " "
            + str(counts[ranged[2]]);
    }
    heavy = tally([pain_drawn("q2", "monster_jorg", 101, seed) for seed in range(300)]);
    assert sorted(heavy.keys()) == ["", "pain3"] and heavy["pain3"] > 55 and heavy["pain3"] < 125;
    spent = sequenced("q2", "monster_jorg", 2);
    damage_opponent(spent, 500);
    assert spent.pain_cooldown == 3.0;
    popped = tally([pain_drawn("q2", "monster_makron", 150, seed) for seed in range(300)]);
    assert popped["pain6"] > 160 and popped["pain6"] < 225;
    assert tally([pain_drawn("q2", "monster_makron", 151, seed) for seed in range(50)]) == {"": 50};
    assert tally([pain_drawn("q2", "monster_berserk", 19, seed) for seed in range(50)]) == {
        "pain1": 50,
    };
    either = tally([pain_drawn("q2", "monster_berserk", 20, seed) for seed in range(300)]);
    assert either["pain1"] > 110 and either["pain2"] > 110;
    small = tally([pain_drawn("q2", "monster_hover", 25, seed) for seed in range(300)]);
    assert sorted(small.keys()) == ["pain2", "pain3"]
        and small["pain2"] > 110
        and small["pain3"] > 110;
    for skill in [1, 2] {
        tank = sequenced("q2", "monster_tank", 1, skill);
        ensure_profiles(tank);
        tank.attack_profile = [
            i
            for i in range(len(tank.profiles))
            if tank.profiles[i].name == "rockets"
        ][0];
        tank.attack_clock = 0.5;
        damage_opponent(tank, 100);
        assert (tank.pain_wait > 0.0) == (skill == 1);
    }
}

test "pain sequences are drawn at the originals' odds with their own waits and sounds" {
    counts: dict[str, int] = {};
    for seed in range(500) {
        grunt = sequenced("q1", "monster_army", seed);
        damage_opponent(grunt, 5);
        name = grunt.rule.pains[grunt.pain_variant - 1].name;
        counts[name] = counts.get(name, 0) + 1;
        assert grunt.pain_cooldown == (0.6 if name == "pain" else 1.1);
        assert abs(grunt.pain_wait - {"pain": 0.6, "painb": 1.4, "painc": 1.3}[name]) < 0.0001;
        assert heard(grunt, "sound/soldier/pain1.wav") == (1 if name == "pain" else 0);
        assert heard(grunt, "sound/soldier/pain2.wav") == (0 if name == "pain" else 1);
    }
    assert counts["pain"] > 70 and counts["pain"] < 130;
    assert counts["painb"] > 160 and counts["painb"] < 240;
    assert counts["painc"] > 160 and counts["painc"] < 240;
    knights = tally([pain_drawn("q1", "monster_knight", 5, seed) for seed in range(500)]);
    assert knights["painb"] > 45 and knights["painb"] < 110;
    long_pains = 0;
    for seed in range(400) {
        ogre = sequenced("q1", "monster_ogre", seed);
        damage_opponent(ogre, 5);
        name = ogre.rule.pains[ogre.pain_variant - 1].name;
        assert ogre.pain_cooldown == (2.0 if name in ["paind", "paine"] else 1.0);
        long_pains += 1 if name in ["paind", "paine"] else 0;
    }
    assert long_pains > 65 and long_pains < 135;
    both = 0;
    for seed in range(400) {
        guard = sequenced("q1", "monster_enforcer", seed);
        damage_opponent(guard, 5);
        name = guard.rule.pains[guard.pain_variant - 1].name;
        first = heard(guard, "sound/enforcer/pain1.wav");
        assert first + heard(guard, "sound/enforcer/pain2.wav") == 1;
        if name in ["paina", "painb"] {
            assert first == 1;
        } elif name == "paind" {
            assert first == 0 and guard.pain_cooldown == 2.0;
        } else {
            both += first;
        }
    }
    assert both > 15 and both < 70;
    dog = sequenced("q1", "monster_dog");
    damage_opponent(dog, 2);
    dog.pain_wait = 0.1;
    damage_opponent(dog, 2);
    assert dog.pain_wait > 0.5 and dog.pain_cooldown == 0.0;
    floats = tally([pain_drawn("q2", "monster_floater", 5, seed) for seed in range(300)]);
    assert floats["pain1"] > 65 and floats["pain1"] < 135 and floats["pain2"] > 165;
    for seed in range(40) {
        guard = sequenced("q2", "monster_infantry", seed);
        damage_opponent(guard, 5);
        assert heard(guard, "sound/infantry/infpain" + str(guard.pain_variant) + ".wav") == 1;
        assert heard(guard, "sound/infantry/infpain" + str(3 - guard.pain_variant) + ".wav") == 0;
    }
    for row in [
        (9, "sound/bosshovr/bhvpain3.wav"),
        (10, "sound/bosshovr/bhvpain1.wav"),
        (29, "sound/bosshovr/bhvpain1.wav"),
        (30, "sound/bosshovr/bhvpain2.wav"),
    ] {
        hornet = sequenced("q2", "monster_boss2");
        damage_opponent(hornet, row[0]);
        assert heard(hornet, row[1]) == 1, str(row[0]);
        assert hornet.rule.pains[hornet.pain_variant - 1].name
            == ("pain_heavy" if row[0] >= 30 else "pain_light");
    }
}

test "who cries out and who flinches follows each pain function" {
    soldier = sequenced("q2", "monster_soldier", 1, 3);
    damage_opponent(soldier, 5);
    assert soldier.pain_wait == 0.0 and heard(soldier, "sound/soldier/solpain1.wav") == 1;
    assert soldier.pain_cooldown == 5.0;
    guard = sequenced("q2", "monster_infantry", 1, 3);
    damage_opponent(guard, 5);
    assert guard.pain_wait == 0.0;
    assert heard(guard, "sound/infantry/infpain1.wav") + heard(guard, "sound/infantry/infpain2.wav")
        == 0;
    hornet = sequenced("q2", "monster_boss2", 1, 3);
    damage_opponent(hornet, 50);
    assert hornet.pain_wait > 0.0 and heard(hornet, "sound/bosshovr/bhvpain2.wav") == 1;
    ducked = sequenced("q2", "monster_infantry");
    ducked.duck_animation = [0, 1, 2, 3, 4];
    ducked.duck_wait = 1.3;
    damage_opponent(ducked, 5);
    assert ducked.pain_wait == 0.0 and ducked.duck_wait == 1.3 and ducked.health == 95;
    flinched = 0;
    for seed in range(60) {
        scrag = sequenced("q1", "monster_wizard", seed);
        damage_opponent(scrag, 20);
        assert heard(scrag, "sound/wizard/wpain.wav") == 1;
        flinched += 1 if scrag.pain_wait > 0.0 else 0;
        shambler = sequenced("q1", "monster_shambler", seed);
        damage_opponent(shambler, 20);
        assert heard(shambler, "sound/shambler/shurt2.wav") == 1;
    }
    assert flinched > 5 and flinched < 35;
    stoic = 0;
    for seed in range(60) {
        rested = sequenced("q1", "monster_hell_knight", seed);
        damage_opponent(rested, 1);
        assert rested.pain_wait > 0.0;
        knight = sequenced("q1", "monster_hell_knight", seed);
        knight.pain_rested = 4.0;
        damage_opponent(knight, 10);
        assert heard(knight, "sound/hknight/pain1.wav") == 1;
        stoic += 1 if knight.pain_wait == 0.0 else 0;
        if knight.pain_wait > 0.0 {
            damage_opponent(knight, 10);
            assert heard(knight, "sound/hknight/pain1.wav") == 1;
        }
    }
    assert stoic > 20 and stoic < 55;
    driver = sequenced("q2", "turret_driver");
    damage_opponent(driver, 20);
    assert driver.pain_wait == 0.0;
}

test "pain frames stagger a monster along its facing without leaving its ground" {
    open_floor = strip(-400.0, 400.0);
    soldier = sequenced("q2", "monster_soldier");
    soldier.pain_variant = 2;
    soldier.pain_wait = pain_length(soldier);
    assert abs(soldier.pain_wait - 0.7) < 0.0001;
    stagger(soldier, open_floor, 0.05);
    assert abs(soldier.standing().x + 13.0 * 1.2) < 0.01;
    assert abs(stagger(soldier, open_floor) + 1.0 * 1.2) < 0.01;
    grunt = sequenced("q1", "monster_army");
    grunt.pain_variant = 2;
    grunt.pain_wait = pain_length(grunt);
    stagger(grunt, open_floor, 0.25);
    assert abs(grunt.standing().x - 22.0) < 0.01;
    assert abs(stagger(grunt, open_floor) - 20.0) < 0.01;
    turned = sequenced("q1", "monster_dog");
    turned.yaw = 1.5707963267948966;
    turned.pain_variant = 2;
    turned.pain_wait = pain_length(turned);
    stagger(turned, open_floor);
    assert abs(turned.pos.y + 44.0) < 0.01 and abs(turned.pos.x) < 0.01;
    for obstacle in ["ledge", "wall"] {
        ground = strip(-18.0 if obstacle == "ledge" else -400.0, 400.0);
        if obstacle == "wall" {
            ground.add_box(
                Vec3(x=-30.0, y=-200.0, z=0.0),
                Vec3(x=-18.0, y=200.0, z=200.0),
                Vec3(),
                Vec3(),
                Vec3(),
            );
        }
        mutant = sequenced("q2", "monster_mutant");
        mutant.pain_variant = 2;
        mutant.pain_wait = pain_length(mutant);
        pain_stagger(mutant, ground, 0.05);
        mutant.advance(0.05);
        assert mutant.pos.x == 0.0 and mutant.standing().x == 0.0, obstacle;
        assert abs(mutant.pos.z - 22.01) < 0.5;
    }
    mutant = sequenced("q2", "monster_mutant");
    mutant.pain_variant = 2;
    mutant.pain_wait = pain_length(mutant);
    pain_stagger(mutant, open_floor, 0.05);
    assert mutant.standing().x == -24.0 and mutant.pos.x == 0.0;
    mutant.advance(0.05);
    assert abs(mutant.pos.x + 12.0) < 0.001;
    mutant.advance(0.05);
    assert mutant.pos.x == -24.0;
    falling = sequenced("q2", "monster_soldier");
    falling.grounded = False;
    falling.pain_variant = 2;
    falling.pain_wait = pain_length(falling);
    assert stagger(falling, open_floor) == 0.0;
    for depth in [3, 0] {
        fish = sequenced("q1", "monster_fish");
        fish.grounded = False;
        fish.water_depth = depth;
        fish.pain_variant = 1;
        fish.pain_wait = pain_length(fish);
        assert abs(stagger(fish, CollisionMap()) - (-48.0 if depth == 3 else 0.0)) < 0.01;
    }
    zombie = sequenced("q1", "monster_zombie");
    damage_opponent(zombie, 30);
    assert zombie.pain_down and zombie.pain_wait == 8.0;
    assert abs(stagger(zombie, open_floor, 1.0) + 23.0) < 0.01;
    assert abs(stagger(zombie, open_floor, 5.0) + 23.0) < 0.01;
    assert abs(stagger(zombie, open_floor) + 15.0) < 0.01;
    world = World();
    victim = sequenced("q2", "monster_infantry");
    victim.attack_wait = 10.0;
    world +>:HasOpponent:+> victim;
    damage_opponent(victim, 5);
    state = CombatState(game="q2");
    player = Player(pos=Vec3(x=3000.0, z=22.01), god_mode=True);
    for tick in range(3) {
        world spawn CombatTick(player=player, collision=open_floor, state=state, dt=1.0 / 60.0);
    }
    assert abs(victim.standing().x + 3.0) < 0.0001, str(victim.standing().x);
    assert abs(victim.pos.x + 1.5) < 0.05, str(victim.pos.x);
}

test "a monster thrown into the air takes its airborne pain" {
    for skill in [1, 3] {
        soldier = sequenced("q2", "monster_soldier_light", 1, skill);
        soldier.velocity = Vec3(z=150.0);
        soldier.grounded = False;
        damage_opponent(soldier, 5);
        assert soldier.rule.pains[soldier.pain_variant - 1].name == "pain4";
        assert abs(soldier.pain_wait - 1.7) < 0.0001;
        assert heard(soldier, "sound/soldier/solpain2.wav") == 1;
    }
    slow = sequenced("q2", "monster_soldier_light");
    slow.velocity = Vec3(z=100.0);
    damage_opponent(slow, 5);
    assert slow.rule.pains[slow.pain_variant - 1].name != "pain4";
    slow.pain_wait = 0.2;
    slow.velocity = Vec3(z=150.0);
    damage_opponent(slow, 5);
    assert slow.rule.pains[slow.pain_variant - 1].name == "pain4";
    assert abs(slow.pain_wait - 1.7) < 0.0001 and heard(slow, "sound/soldier/solpain2.wav") == 1;
    slow.pain_wait = 0.4;
    damage_opponent(slow, 5);
    assert abs(slow.pain_wait - 0.4) < 0.0001;
    for skill in [1, 3] {
        gladiator = sequenced("q2", "monster_gladiator", 1, skill);
        gladiator.velocity = Vec3(z=150.0);
        damage_opponent(gladiator, 5);
        if skill == 3 {
            assert gladiator.pain_wait == 0.0;
        } else {
            assert gladiator.rule.pains[gladiator.pain_variant - 1].name == "pain_air";
            assert abs(gladiator.pain_wait - 0.7) < 0.0001;
        }
    }
    standing = sequenced("q2", "monster_gladiator");
    damage_opponent(standing, 5);
    assert standing.rule.pains[standing.pain_variant - 1].name == "pain";
    standing.velocity = Vec3(z=150.0);
    damage_opponent(standing, 5);
    assert standing.rule.pains[standing.pain_variant - 1].name == "pain_air";
}

test "death sequences are drawn by each die function's rule" {
    for row in [(3.0, True), (6.5, True), (-0.5, True), (7.5, False), (-20.0, False)] {
        soldier = sequenced("q2", "monster_soldier_light");
        soldier.struck = Vec3(z=soldier.pos.z + row[0]);
        damage_opponent(soldier, 25);
        name = soldier.rule.deaths[soldier.death_variant - 1].name;
        assert (name == "death3") == row[1], str(row[0]);
        assert soldier.struck is None;
    }
    spread = tally([death_drawn("q2", "monster_soldier", 25, seed) for seed in range(500)]);
    assert sorted(spread.keys()) == ["death1", "death2", "death4", "death5", "death6"];
    for name in spread.keys() {
        assert spread[name] > 60 and spread[name] < 140, name;
    }
    assert tally([death_drawn("q2", "monster_berserk", 50, seed) for seed in range(20)]) == {
        "death1": 20,
    };
    assert tally([death_drawn("q2", "monster_berserk", 49, seed) for seed in range(20)]) == {
        "death2": 20,
    };
    for seed in range(60) {
        guard = sequenced("q2", "monster_infantry", seed);
        damage_opponent(guard, 120);
        name = guard.rule.deaths[guard.death_variant - 1].name;
        assert heard(guard, "sound/infantry/infdeth1.wav") == (1 if name == "death2" else 0);
        assert heard(guard, "sound/infantry/infdeth2.wav") == (0 if name == "death2" else 1);
        maiden = sequenced("q2", "monster_chick", seed);
        damage_opponent(maiden, 200);
        assert heard(maiden, "sound/chick/chkdeth" + str(maiden.death_variant) + ".wav") == 1;
    }
    thirds = tally([death_drawn("q2", "monster_infantry", 10, seed) for seed in range(300)]);
    assert thirds["death1"] > 65 and thirds["death2"] > 65 and thirds["death3"] > 65;
    for halved in [
        ("q1", "monster_army", "die", "cdie"),
        ("q1", "monster_dog", "die", "dieb"),
        ("q1", "monster_knight", "die", "dieb"),
        ("q1", "monster_hell_knight", "die", "dieb"),
        ("q1", "monster_enforcer", "die", "fdie"),
        ("q1", "monster_ogre", "die", "bdie"),
        ("q2", "monster_brain", "death1", "death2"),
        ("q2", "monster_mutant", "death1", "death2"),
        ("q2", "monster_chick", "death1", "death2"),
    ] {
        halves = tally([death_drawn(halved[0], halved[1], 10, seed) for seed in range(300)]);
        assert sorted(halves.keys()) == sorted([halved[2], halved[3]]), halved[1];
        assert halves[halved[2]] > 110 and halves[halved[3]] > 110, halved[1];
    }
    ogre = sequenced("q1", "monster_ogre");
    damage_opponent(ogre, 220);
    assert heard(ogre, "sound/ogre/ogdth.wav") == 1;
    burst = sequenced("q2", "monster_soldier");
    burst.gib_rule = GibRule(threshold=-30);
    damage_opponent(burst, 200);
    assert burst.gibbed and burst.death_variant == 0;
}

test "death frames carry their strides and stay on the ground" {
    floor = strip(-400.0, 400.0);
    for row in [
        ("q1", "monster_army", "cdie", -29.0),
        ("q1", "monster_enforcer", "die", 34.0),
        ("q1", "monster_ogre", "bdie", 41.0),
        ("q1", "monster_hell_knight", "die", 46.0),
        ("q2", "monster_soldier", "death1", -42.0),
        ("q1", "monster_army", "die", 0.0),
    ] {
        body = sequenced(row[0], row[1]);
        body.health = 0;
        body.death_variant = 1 + [sequence.name for sequence in body.rule.deaths].index(row[2]);
        for tick in range(100) {
            death_stride(body, floor, 0.05);
            body.advance(0.05);
            body.animation_time += 0.5;
        }
        assert abs(body.pos.x - row[3]) < 0.01, row[1] + " " + str(body.pos.x);
    }
    brink = strip(-12.0, 400.0);
    body = sequenced("q1", "monster_army");
    body.health = 0;
    body.death_variant = 2;
    for tick in range(100) {
        death_stride(body, brink, 0.05);
        body.advance(0.05);
        body.animation_time += 0.5;
    }
    assert body.pos.x >= -12.01 and body.pos.x < -8.99 and abs(body.pos.z - 22.01) < 0.05;
    world = World();
    grunt = sequenced("q1", "monster_army", 3);
    grunt.death_animations = [[10 + i for i in range(10)], [30 + i for i in range(11)]];
    grunt.death_animation = grunt.death_animations[0];
    world +>:HasOpponent:+> grunt;
    damage_opponent(grunt, 40);
    backs = grunt.death_variant == 2;
    assert grunt.death_animation == grunt.death_animations[grunt.death_variant - 1];
    state = CombatState(game="q1");
    player = Player(pos=Vec3(x=3000.0, z=22.01), god_mode=True);
    for tick in range(120) {
        world spawn CombatTick(player=player, collision=floor, state=state, dt=1.0 / 60.0);
    }
    assert grunt.visual.first == grunt.death_animation[-1];
    assert abs(grunt.pos.x - (-29.0 if backs else 0.0)) < 0.05;
}

test "a corpse keeps its box until its death ends and is then left its dead box" {
    world = World();
    soldier = sequenced("q2", "monster_soldier");
    soldier.pos = Vec3(x=200.0, z=22.0);
    soldier.gib_rule = GibRule(threshold=-30);
    soldier.death_animations = [
        [i for i in range(len(sequence.frames))]
        for sequence in soldier.rule.deaths
    ];
    world +>:HasOpponent:+> soldier;
    damage_opponent(soldier, 35);
    assert soldier.health == 0 and not soldier.gibbed and not corpse_settled(soldier);
    high = world spawn Aim(start=Vec3(z=22.0), finish=Vec3(x=600.0, z=22.0), height=22.0);
    assert high.target is soldier;
    soldier.animation_time = float(len(soldier.death_animation));
    assert corpse_settled(soldier);
    high = world spawn Aim(start=Vec3(z=22.0), finish=Vec3(x=600.0, z=22.0), height=22.0);
    assert high.target is None;
    low = world spawn Aim(start=Vec3(z=-16.0), finish=Vec3(x=600.0, z=-16.0), height=22.0);
    assert low.target is soldier;
    tank_rule = enemy_rule("q2", "monster_tank");
    assert tank_rule is not None;
    assert [tank_rule.dead_width, tank_rule.dead_bottom, tank_rule.dead_top] == [16.0, -16.0, 0.0];
    for row in [
        ("monster_chick", 16.0, 0.0, 16.0),
        ("monster_supertank", 60.0, 0.0, 72.0),
        ("monster_boss2", 56.0, 0.0, 80.0),
        ("monster_makron", 60.0, 0.0, 72.0),
        ("monster_infantry", 16.0, -24.0, -8.0),
    ] {
        rule = enemy_rule("q2", row[0]);
        assert rule is not None;
        assert [rule.dead_width, rule.dead_bottom, rule.dead_top] == [
            row[1],
            row[2],
            row[3],
        ], row[0];
    }
}

test "a death in progress and a held attack survive a save" {
    world = World();
    level = Level(name="sequences");
    level.bsp.game = "q2";
    state = CombatState(game="q2");
    player = Player(pos=Vec3(x=3000.0, z=22.0), god_mode=True);
    soldier = sequenced("q2", "monster_soldier", 5);
    soldier.death_animations = [
        [100 * (i + 1) + j for j in range(len(soldier.rule.deaths[i].frames))]
        for i in range(len(soldier.rule.deaths))
    ];
    soldier.death_animation = soldier.death_animations[0];
    holder = sequenced("q2", "monster_infantry");
    holder.attack_wait = 10.0;
    world +>:HasOpponent:+> soldier;
    world +>:HasOpponent:+> holder;
    soldier.struck = Vec3(z=soldier.pos.z + 3.0);
    damage_opponent(soldier, 35);
    assert soldier.rule.deaths[soldier.death_variant - 1].name == "death3";
    for tick in range(63) {
        world spawn CombatTick(
            player=player, collision=level.collision, state=state, dt=1.0 / 60.0
        );
    }
    assert soldier.visual.first == soldier.death_animations[5][10];
    holder.readied = 1;
    soldier.death_burst = 2;
    saved = snapshot(world, level, player, state);
    assert "SEQUENCE" in [line.split()[0] for line in saved.splitlines()[3:]];
    drawn = soldier.death_variant;
    played = soldier.animation_time;
    soldier.death_variant = 0;
    soldier.death_animation = soldier.death_animations[0];
    soldier.animation_time = 0.0;
    soldier.death_burst = 0;
    holder.readied = -1;
    restore(world, level, player, state, saved);
    assert soldier.death_burst == 2;
    soldier.death_burst = 0;
    assert soldier.death_variant == drawn and abs(soldier.animation_time - played) < 0.0001;
    assert holder.pain_rested == 1000.0;
    assert soldier.death_animation == soldier.death_animations[5];
    assert soldier.visual.first == soldier.death_animations[5][10];
    assert holder.readied == 1;
    for tick in range(6) {
        world spawn CombatTick(
            player=player, collision=level.collision, state=state, dt=1.0 / 60.0
        );
    }
    assert soldier.visual.first == soldier.death_animations[5][11];
    plain = "\n".join([line for line in saved.splitlines() if not line.startswith("SEQUENCE")])
        + "\n";
    restore(world, level, player, state, plain);
    assert soldier.death_variant == 0 and holder.readied == -1;
    assert soldier.visual.first == soldier.death_animations[0][-1];
}

def in_pain(game: str, kind: str, name: str, seed: int = 1) -> Opponent;

test "pain and death frames make the sounds their frame functions do" {
    nothing = CollisionMap();
    tank = in_pain("q2", "monster_tank", "pain3");
    stagger(tank, nothing, 1.45);
    assert heard(tank, "sound/tank/step.wav") == 0;
    stagger(tank, nothing);
    assert heard(tank, "sound/tank/step.wav") == 1;
    jorg = in_pain("q2", "monster_jorg", "pain3");
    stagger(jorg, nothing, 0.45);
    assert heard(jorg, "sound/boss3/step1.wav") == 1 and heard(jorg, "sound/boss3/step2.wav") == 1;
    stagger(jorg, nothing);
    assert heard(jorg, "sound/boss3/step1.wav") == 2 and heard(jorg, "sound/boss3/step2.wav") == 2;
    taunts: dict[str, int] = {};
    for seed in range(300) {
        makron = in_pain("q2", "monster_makron", "pain6", seed);
        stagger(makron, nothing, 2.25);
        assert heard(makron, "sound/makron/popup.wav") == 1;
        assert heard(makron, "sound/makron/voice.wav")
            + heard(makron, "sound/makron/voice3.wav")
            + heard(makron, "sound/makron/voice4.wav")
            == 0;
        stagger(makron, nothing);
        for path in [
            "sound/makron/voice4.wav",
            "sound/makron/voice3.wav",
            "sound/makron/voice.wav",
        ] {
            taunts[path] = taunts.get(path, 0) + heard(makron, path);
        }
    }
    assert taunts["sound/makron/voice4.wav"]
        + taunts["sound/makron/voice3.wav"]
        + taunts["sound/makron/voice.wav"]
        == 300;
    assert taunts["sound/makron/voice4.wav"] > 60 and taunts["sound/makron/voice4.wav"] < 120;
    assert taunts["sound/makron/voice.wav"] > 90 and taunts["sound/makron/voice.wav"] < 150;
    zombie = in_pain("q1", "monster_zombie", "painb");
    stagger(zombie, nothing, 0.75);
    assert heard(zombie, "sound/zombie/z_fall.wav") == 0;
    stagger(zombie, nothing, 0.1);
    assert heard(zombie, "sound/zombie/z_fall.wav") == 1;
    downed = sequenced("q1", "monster_zombie");
    damage_opponent(downed, 30);
    ground = strip(-400.0, 400.0);
    stagger(downed, ground, 0.95);
    assert heard(downed, "sound/zombie/z_fall.wav") == 1
        and heard(downed, "sound/zombie/z_idle.wav") == 0;
    stagger(downed, ground, 5.0);
    assert heard(downed, "sound/zombie/z_idle.wav") == 0;
    stagger(downed, ground, 0.3);
    assert heard(downed, "sound/zombie/z_fall.wav") == 1
        and heard(downed, "sound/zombie/z_idle.wav") == 1;
    for row in [
        ("monster_tank", "sound/tank/tnkdeth2.wav", 2.65, 0, 2.8, 1),
        ("monster_makron", "sound/makron/step1.wav", 5.75, 3, 9.5, 5),
    ] {
        world = World();
        body = sequenced("q2", row[0]);
        world +>:HasOpponent:+> body;
        damage_opponent(body, body.rule.health + 5);
        assert body.health == 0 and body.death_variant == 1;
        state = CombatState(game="q2");
        player = Player(pos=Vec3(x=3000.0, z=22.0), god_mode=True);
        for tick in range(int(row[2] * 60.0 + 0.5)) {
            world spawn CombatTick(player=player, collision=nothing, state=state, dt=1.0 / 60.0);
        }
        assert heard(body, row[1]) == row[3], row[0];
        for tick in range(int((row[4] - row[2]) * 60.0 + 0.5)) {
            world spawn CombatTick(player=player, collision=nothing, state=state, dt=1.0 / 60.0);
        }
        assert heard(body, row[1]) == row[5], row[0];
        if row[0] == "monster_makron" {
            assert heard(body, "sound/makron/step2.wav") == 4;
            assert heard(body, "sound/makron/bhit.wav") == 1
                and heard(body, "sound/makron/brain1.wav") == 1;
        }
    }
}

test "the fiend, the zombie and the Scrag follow their own pain and die functions" {
    leaper = sequenced("q1", "monster_demon1");
    leaper.leaping = True;
    damage_opponent(leaper, 100);
    assert leaper.pain_wait == 0.0 and heard(leaper, "sound/demon/dpain1.wav") == 0;
    shrugged = 0;
    for seed in range(40) {
        fiend = sequenced("q1", "monster_demon1", seed);
        damage_opponent(fiend, 2);
        assert heard(fiend, "sound/demon/dpain1.wav") == 1 and fiend.pain_cooldown == 1.0;
        shrugged += 1 if fiend.pain_wait == 0.0 else 0;
        damage_opponent(fiend, 150);
        assert heard(fiend, "sound/demon/dpain1.wav") == 1;
    }
    assert shrugged > 30;
    zombie = sequenced("q1", "monster_zombie");
    damage_opponent(zombie, 8);
    assert zombie.pain_wait == 0.0 and zombie.health == 60;
    damage_opponent(zombie, 10);
    assert zombie.pain_wait > 0.0 and not zombie.pain_down and zombie.pain_cooldown == 0.0;
    zombie.pain_wait = 0.0;
    damage_opponent(zombie, 10);
    assert zombie.pain_wait > 0.0 and not zombie.pain_down;
    zombie.pain_wait = 0.4;
    damage_opponent(zombie, 10);
    assert abs(zombie.pain_wait - 0.4) < 0.0001
        and zombie.pain_cooldown == 3.0
        and not zombie.pain_down;
    zombie.pain_wait = 0.0;
    zombie.pain_cooldown = 2.0;
    damage_opponent(zombie, 10);
    assert zombie.pain_down and zombie.pain_wait == 8.0;
    damage_opponent(zombie, 30);
    assert zombie.pain_wait == 8.0;
    for seed in range(30) {
        scrag = sequenced("q1", "monster_wizard", seed);
        damage_opponent(scrag, 100);
        assert scrag.health == 0 and not scrag.grounded;
        assert abs(scrag.velocity.x) <= 200.0 and abs(scrag.velocity.y) <= 200.0;
        assert scrag.velocity.z >= 100.0 and scrag.velocity.z <= 200.0;
    }
}

test "a Q1 body blocks until the frame its die function clears it" {
    for row in [
        ("monster_army", 2),
        ("monster_knight", 2),
        ("monster_hell_knight", 2),
        ("monster_enforcer", 2),
        ("monster_ogre", 2),
        ("monster_wizard", 2),
        ("monster_shambler", 2),
        ("monster_demon1", 5),
        ("monster_fish", 20),
        ("monster_dog", 0),
        ("monster_shalrath", 0),
    ] {
        rule = enemy_rule("q1", row[0]);
        assert rule is not None;
        for sequence in rule.deaths {
            assert sequence.unsolid_frame == row[1], row[0] + ":" + sequence.name;
        }
    }
    grunt = sequenced("q1", "monster_army");
    grunt.visual.visible = True;
    beside = grunt.pos.sub(Vec3(x=20.0, z=22.0));
    assert actor_overlap(beside, 0.0, grunt) is not None;
    damage_opponent(grunt, 40);
    grunt.visual.visible = True;
    assert grunt.health == 0 and actor_overlap(beside, 0.0, grunt) is not None;
    grunt.animation_time = 1.9;
    assert actor_overlap(beside, 0.0, grunt) is not None;
    grunt.animation_time = 2.0;
    assert actor_overlap(beside, 0.0, grunt) is None;
    dog = sequenced("q1", "monster_dog");
    dog.visual.visible = True;
    damage_opponent(dog, 40);
    dog.visual.visible = True;
    assert actor_overlap(dog.pos.sub(Vec3(x=20.0, z=22.0)), 0.0, dog) is None;
    soldier = sequenced("q2", "monster_soldier");
    soldier.visual.visible = True;
    damage_opponent(soldier, 35);
    soldier.visual.visible = True;
    assert actor_overlap(soldier.pos.sub(Vec3(x=20.0, z=22.0)), 0.0, soldier) is None;
    flat = strip(-400.0, 400.0);
    zombie = sequenced("q1", "monster_zombie");
    zombie.visual.visible = True;
    over = zombie.pos.sub(Vec3(x=20.0, z=22.0));
    damage_opponent(zombie, 30);
    stagger(zombie, flat, 0.85);
    assert actor_overlap(over, 0.0, zombie) is not None;
    stagger(zombie, flat, 0.1);
    assert actor_overlap(over, 0.0, zombie) is None;
    stagger(zombie, flat, 5.0);
    assert actor_overlap(over, 0.0, zombie) is None;
    blocker = Player(pos=zombie.pos.add(Vec3(x=10.0)));
    for tick in range(4) {
        pain_stagger(zombie, flat, 0.05, blocker);
        zombie.pain_wait = max(0.0, zombie.pain_wait - 0.05);
    }
    assert zombie.pain_wait > 6.5 and actor_overlap(over, 0.0, zombie) is None;
    assert heard(zombie, "sound/zombie/z_idle.wav") == 0;
    stagger(zombie, flat, 5.3);
    assert heard(zombie, "sound/zombie/z_idle.wav") == 1;
    assert actor_overlap(over, 0.0, zombie) is not None;
    for crowded in [True, False] {
        lying = sequenced("q1", "monster_zombie");
        damage_opponent(lying, 30);
        stagger(lying, flat, 5.95);
        dog = sequenced("q1", "monster_dog");
        dog.visual.visible = True;
        dog.pos = lying.pos.add(Vec3(x=10.0));
        crowd = StepField();
        if crowded {
            crowd.file(dog);
        }
        for tick in range(4) {
            pain_stagger(lying, flat, 0.05, None, crowd);
            lying.pain_wait = max(0.0, lying.pain_wait - 0.05);
        }
        assert (lying.pain_wait > 6.5) == crowded;
    }
}

test "an insane marine cries with the player's voice for its health" {
    for row in [(100, 10, 100), (100, 30, 75), (60, 15, 50), (40, 20, 25), (100, 26, 75)] {
        for skill in [1, 3] {
            cried: dict[str, int] = {};
            for seed in range(30) {
                marine = sequenced("q2", "misc_insane", seed, skill);
                marine.health = row[0];
                damage_opponent(marine, row[1]);
                assert (marine.pain_wait > 0.0) == (skill == 1);
                for voice in [1, 2] {
                    path = "sound/player/male/pain" + str(row[2]) + "_" + str(voice) + ".wav";
                    cried[path] = cried.get(path, 0) + heard(marine, path);
                }
                assert len(marine.rule.pains[marine.pain_variant - 1].frames) == 11 or skill == 3;
            }
            counts = [count for count in cried.values()];
            assert counts[0] + counts[1] == 30 and counts[0] > 5 and counts[1] > 5, str(row[2]);
        }
    }
    crawler = enemy_rule("q2", "misc_insane", 4);
    hung = enemy_rule("q2", "misc_insane", 8);
    assert crawler is not None and hung is not None;
    assert len(crawler.pains) == 8 and len(crawler.pains[0].frames) == 9;
    assert hung.pains[0].frames == ["cross" + str(i) for i in range(16, 31)];
    assert len(hung.pains[0].events[0].sounds) == 8 and hung.pains[0].events[0].frame == 0;
    deaths: dict[str, int] = {};
    for seed in range(200) {
        marine = sequenced("q2", "misc_insane", seed);
        damage_opponent(marine, 120);
        for cry in range(1, 5) {
            path = "sound/player/male/death" + str(cry) + ".wav";
            deaths[path] = deaths.get(path, 0) + heard(marine, path);
        }
    }
    assert len(deaths) == 4 and sum([count for count in deaths.values()]) == 200;
    for count in deaths.values() {
        assert count > 25;
    }
}

test "Jorg shrugs off a little more pain while it attacks" {
    rule = enemy_rule("q2", "monster_jorg");
    assert rule is not None;
    for profile in rule.attacks {
        if profile.name == "chainguns" {
            assert profile.pain_shrugs == [0.005] * 8 + [0.00005] * 6;
        } else {
            assert profile.name == "bfg" and profile.pain_shrugs == [0.005] * 8;
        }
    }
    for row in [(0.35, True), (0.95, False)] {
        jorg = sequenced("q2", "monster_jorg");
        ensure_profiles(jorg);
        sure = [profile for profile in jorg.profiles if profile.name == "bfg"][0];
        sure.pain_shrugs = [1.0] * 8;
        jorg.attack_profile = jorg.profiles.index(sure);
        jorg.attack_clock = row[0];
        damage_opponent(jorg, 80);
        assert (jorg.pain_wait == 0.0) == row[1];
    }
}

def fall(world: World, body: Opponent, name: str, target: Player, seconds: float);

test "a dying soldier's and a dying infantry's guns go off as they fall" {
    bystander = Player(pos=Vec3(x=3000.0, y=3000.0, z=22.0), god_mode=True);
    world = World();
    soldier = sequenced("q2", "monster_soldier_light");
    soldier.yaw = 1.5707963267948966;
    fall(world, soldier, "death1", bystander, 2.05);
    assert not [world ->:HasProjectile:->];
    fall(world, soldier, "death1", bystander, 0.1);
    bolts = [world ->:HasProjectile:->][?:Projectile];
    assert len(bolts) == 1 and bolts[0].damage == 5 and bolts[0].hostile;
    assert abs(bolts[0].velocity.y - 600.0) < 0.01 and abs(bolts[0].velocity.x) < 0.01;
    muzzle = soldier.pos.add(Vec3(x=4.08, y=33.12, z=-22.0 - 12.48));
    assert bolts[0].pos.sub(muzzle).length() < 0.01;
    fall(world, soldier, "death1", bystander, 0.3);
    assert len([world ->:HasProjectile:->]) == 2;
    quiet = sequenced("q2", "monster_soldier_light", 2);
    quiet.pos = Vec3(x=500.0, z=22.01);
    fall(world, quiet, "death2", bystander, 3.0);
    assert len([world ->:HasProjectile:->]) == 2;
    for seed in range(12) {
        scene = World();
        gunner = sequenced("q2", "monster_soldier_ss", seed);
        shots = Speaker(path="sound/soldier/solatck3.wav", origin=Vec3());
        gunner.speakers.append(shots);
        gunner.speaker_paths.append(shots.path);
        fall(scene, gunner, "death1", bystander, 2.15);
        assert shots.requests == 1 and gunner.death_burst >= 3 and gunner.death_burst <= 10;
        first = 1 + gunner.death_burst;
        fall(scene, gunner, "death1", bystander, float(first - 1) * 0.1);
        assert shots.requests == first and int(gunner.animation_time) == 21;
        fall(scene, gunner, "death1", bystander, 3.0);
        assert shots.requests >= first + 4 and shots.requests <= first + 11;
        assert gunner.death_burst == 0 and gunner.animation_time >= 36.0;
    }
    rule = enemy_rule("q2", "monster_infantry");
    assert rule is not None;
    dying = [sequence for sequence in rule.deaths if sequence.name == "death2"][0].events;
    assert [event.frame for event in dying] == [10 + shot for shot in range(12)];
    assert dying[0].muzzle.sub(Vec3(x=18.2, y=7.5, z=15.4)).length() < 0.001;
    assert [dying[0].aim_pitch, dying[0].aim_yaw] == [0.0, 5.0];
    assert [dying[11].aim_pitch, dying[11].aim_yaw] == [90.0, 35.0];
    assert not [
        sequence
        for sequence in rule.deaths
        if sequence.name != "death2" and sequence.events
    ];
    field = World();
    infantry = sequenced("q2", "monster_infantry");
    rounds = Speaker(path="sound/infantry/infatck1.wav", origin=Vec3());
    infantry.speakers.append(rounds);
    infantry.speaker_paths.append(rounds.path);
    unlucky = Player(pos=Vec3(x=100.0, y=-15.0, z=22.01));
    fall(field, infantry, "death2", unlucky, 0.95);
    assert rounds.requests == 0 and unlucky.health == 100;
    fall(field, infantry, "death2", unlucky, 0.1);
    assert rounds.requests == 1 and unlucky.health == 97;
    fall(field, infantry, "death2", unlucky, 2.0);
    assert rounds.requests == 12;
}

test "the dying Makron leaves its torso twitching beside it" {
    rule = enemy_rule("q2", "monster_makron");
    assert rule is not None and len(rule.deaths) == 1;
    left = [event for event in rule.deaths[0].events if event.leaves is not None];
    assert len(left) == 1 and left[0].frame == 0 and left[0].leaves is not None;
    torso_rule = left[0].leaves;
    assert torso_rule.frames == ["death" + str(301 + i) for i in range(19)];
    assert [torso_rule.offset.x, torso_rule.offset.y, torso_rule.offset.z] == [0.0, -84.0, 0.0];
    assert torso_rule.sound == "sound/makron/spine.wav";
    for key in ORIGINAL_SEQUENCES {
        other = enemy_rule(key.split(":")[0], key.split(":")[1]);
        assert other is not None;
        for sequence in other.pains + other.deaths {
            for event in sequence.events {
                assert event.leaves is None or key == "q2:monster_makron", key;
            }
        }
    }
    world = World();
    level = Level(name="torso");
    level.bsp.game = "q2";
    state = CombatState(game="q2");
    player = Player(pos=Vec3(x=3000.0, z=22.0), god_mode=True);
    makron = sequenced("q2", "monster_makron");
    makron.pos = Vec3(x=100.0, y=50.0, z=22.01);
    ground = strip(-400.0, 400.0);
    makron.visual.offset = Vec3(z=-22.0);
    makron.yaw = 1.0;
    torso = Fixture(pos=Vec3(), frames=[346 + i for i in range(19)]);
    torso.visual.visible = False;
    hum = Speaker(path="sound/makron/spine.wav", origin=Vec3(), looping=True);
    world +>:HasOpponent:+> makron;
    world +>:HasFixture:+> torso;
    world +>:HasSpeaker:+> hum;
    torso +>:Hums:+> hum;
    makron +>:Sheds:+> torso;
    assert leaving_of(makron) is torso;
    world spawn CombatTick(player=player, collision=ground, state=state, dt=1.0 / 60.0);
    world spawn FixtureTick(dt=1.0 / 60.0);
    assert not torso.visual.visible and not hum.playing;
    makron.health = 1;
    damage_opponent(makron, 50);
    assert makron.health == 0 and makron.death_variant == 1;
    world spawn CombatTick(player=player, collision=ground, state=state, dt=1.0 / 60.0);
    assert torso.visual.visible and hum.playing;
    assert abs(torso.pos.x - 100.0) < 0.0001 and abs(torso.pos.y + 34.0) < 0.0001;
    assert abs(torso.pos.z - 0.01) < 0.0001 and torso.yaw == 1.0;
    assert hum.origin.sub(torso.pos).length() == 0.0;
    shown: list[int] = [];
    for frame in range(21) {
        world spawn FixtureTick(dt=0.1);
        shown.append(torso.visual.first);
    }
    assert shown == [347 + i for i in range(18)] + [346, 347, 348];
    torso.pos = Vec3(x=7.0);
    for tick in range(120) {
        world spawn CombatTick(player=player, collision=ground, state=state, dt=1.0 / 60.0);
    }
    assert torso.pos.x == 7.0;
    torso.pos = Vec3(x=100.0, y=-34.0, z=0.01);
    saved = snapshot(world, level, player, state);
    assert "LEFT" in [line.split()[0] for line in saved.splitlines()[3:]];
    turned = torso.clock;
    torso.visual.visible = False;
    torso.pos = Vec3();
    torso.yaw = 0.0;
    torso.clock = 0.0;
    hum.origin = Vec3();
    restore(world, level, player, state, saved);
    assert torso.visual.visible and hum.playing and torso.yaw == 1.0;
    assert abs(torso.pos.y + 34.0) < 0.0001 and abs(torso.clock - turned) < 0.0001;
    assert abs(hum.origin.y + 34.0) < 0.0001;
    blown = sequenced("q2", "monster_makron", 2);
    spare = Fixture(pos=Vec3(), frames=[346 + i for i in range(19)]);
    spare.visual.visible = False;
    scene = World();
    scene +>:HasOpponent:+> blown;
    scene +>:HasFixture:+> spare;
    blown +>:Sheds:+> spare;
    blown.gibbed = True;
    blown.health = 0;
    scene spawn CombatTick(player=player, collision=ground, state=state, dt=1.0 / 60.0);
    assert not spare.visual.visible;
}
