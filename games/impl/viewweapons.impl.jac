impl view_weapons(game: str) -> list[ViewWeaponRule] {
    if game == "passion" {
        held: list[ViewWeaponRule] = [];
        for source in ["q1", "q2", "q3"] {
            for rule in game_view_weapons(source) {
                rule.game = source;
                rule.game_slot = rule.slot;
                rule.slot = passion_slot(source, rule.slot);
                held.append(rule);
            }
        }
        return held;
    }
    rules = game_view_weapons(game);
    for rule in rules {
        rule.game = game;
        rule.game_slot = rule.slot;
    }
    return rules;
}

impl game_view_weapons(game: str) -> list[ViewWeaponRule] {
    result: list[ViewWeaponRule] = [];
    if game == "q1" {
        names = ["axe", "shot", "shot2", "nail", "nail2", "rock", "rock2", "light"];
        lasts = [4, 6, 6, 8, 8, 6, 6, 4];
        for i in range(len(names)) {
            looping = names[i] in ["nail", "nail2", "light"];
            result.append(
                ViewWeaponRule(
                    slot=i + 1,
                    model="progs/v_" + names[i] + ".mdl",
                    fire_first=1,
                    fire_last=lasts[i],
                    loop_first=1 if looping else -1,
                    loop_last=lasts[i] if looping else -1,
                    release_idle=looping,
                    swings=[0, 4, 0, 4] if names[i] == "axe" else [],
                ),
            );
        }
    } elif game == "q2" {
        names = [
            "blast",
            "shotg",
            "shotg2",
            "machn",
            "chain",
            "launch",
            "rocket",
            "hyperb",
            "rail",
            "bfg",
            "handgr",
        ];
        ranges = [
            (4, 8, 52, 55),
            (7, 18, 36, 39),
            (6, 17, 57, 61),
            (3, 5, 45, 49),
            (4, 31, 61, 64),
            (5, 16, 59, 64),
            (4, 12, 50, 54),
            (5, 20, 49, 53),
            (3, 18, 56, 61),
            (8, 32, 55, 58),
            (0, 15, 48, 48),
        ];
        pauses = [
            [19, 32],
            [22, 28, 34],
            [29, 42],
            [23],
            [38, 43, 51],
            [34, 51],
            [25, 33, 42],
            [],
            [],
            [39, 45, 50],
            [29, 34, 39, 48],
        ];
        for i in range(len(names)) {
            limits = ranges[i];
            switching = limits[3] > limits[2];
            rule = ViewWeaponRule(
                slot=i + 1,
                model="models/weapons/v_" + names[i] + "/tris.md2",
                fire_first=limits[0] + 2,
                fire_last=limits[1],
                idle_first=limits[1] + 1,
                idle_last=limits[2],
                pause_frames=pauses[i],
                blend_frames=True,
                lower_first=limits[2] + 1 if switching else -1,
                lower_last=limits[3] if switching else -1,
                raise_first=0 if switching else -1,
                raise_last=limits[0] if switching else -1,
            );
            rule.kick_back = 3.0
                if names[i] == "rail"
                else (0.0 if names[i] in ["machn", "chain", "handgr"] else 2.0);
            if names[i] == "machn" {
                rule.loop_first = 4;
                rule.loop_last = 5;
                rule.kick_shake = 0.35;
                rule.kick_twist = [0.0, 0.7, 0.7];
            } elif names[i] == "chain" {
                rule.loop_first = 15;
                rule.loop_last = 21;
                rule.release_skip = 14;
                rule.kick_shake = 0.35;
                rule.kick_twist = [0.7, 0.7, 0.7];
            } elif names[i] == "hyperb" {
                rule.loop_first = 6;
                rule.loop_last = 11;
            }
            result.append(rule);
        }
    } elif game == "q3" {
        for weapon in weapon_rules(game) {
            model = weapon.model or "models/weapons2/gauntlet/gauntlet.md3";
            result.append(
                ViewWeaponRule(
                    slot=weapon.slot,
                    model=model,
                    hand=model[:-4] + "_hand.md3",
                    fire_first=1,
                    fire_last=6,
                    lower_first=6,
                    lower_last=10,
                    raise_first=11,
                    raise_last=14,
                    switch_rate=20.0,
                    blend_frames=True,
                ),
            );
        }
    }
    return result;
}
