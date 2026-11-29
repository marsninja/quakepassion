impl pick_stretch(dice: Stream, role: str, focus: list[str], used: list[str]) -> list[str] {
    rows = [row for row in library_stretches() if row[2] == role];
    mine = [row for row in rows if row[0] in focus];
    pure = os.getenv("QP_PREFAB_PURE", "") == "1";
    taken = pure or dice.chance(0.94) or role == "start";
    pool = mine if mine and taken else rows;
    fresh = [row for row in pool if (row[0] + ":" + row[1]) not in used];
    if not fresh and not pure {
        fresh = [row for row in rows if (row[0] + ":" + row[1]) not in used];
    }
    if fresh {
        pool = fresh;
    }
    row = pool[dice.below(len(pool))];
    used.append(row[0] + ":" + row[1]);
    return [row[0], row[1]];
}

impl solo_chain(spec: str) -> list[Prefab] {
    parts = spec.split(":");
    role = parts[2] if len(parts) > 2 else "flow";
    nodes: list[Prefab] = [];
    if role == "start" {
        opening = make_stretch(parts[0], parts[1]);
        closing = TestEnd();
        opening +>:Next:+> closing;
        nodes = [opening, closing];
    } elif role == "keyroom" {
        first = TestStart();
        room = make_stretch(parts[0], parts[1], "key_silver");
        locked = TestEnd();
        locked.locked = "key_silver";
        first +>:Next:+> room;
        first +>:Next:+> locked;
        nodes = [first, room, locked];
    } elif role == "gate" {
        first = TestStart();
        holder = TestKey();
        gate = make_stretch(parts[0], parts[1], "key_silver");
        first +>:Next:+> gate;
        first +>:Next:+> holder;
        nodes = [first, gate, holder];
    } elif role == "end" {
        first = TestStart();
        ending = make_stretch(parts[0], parts[1]);
        first +>:Next:+> ending;
        nodes = [first, ending];
    } else {
        first = TestStart();
        middle = make_stretch(parts[0], parts[1]);
        after = TestEnd();
        first +>:Next:+> middle;
        middle +>:Next:+> after;
        nodes = [first, middle, after];
    }
    for (number, prefab) in enumerate(nodes) {
        prefab.number = number;
    }
    return nodes;
}

impl prefab_chain(dice: Stream, depth: int, grand: bool = True) -> list[Prefab] {
    solo = os.getenv("QP_PREFAB_SOLO", "");
    if solo {
        return solo_chain(solo);
    }
    danger = min(1.0, float(depth - 1) / 5.0);
    named = os.getenv("QP_PREFAB_FOCUS", "");
    focus = named.split(",") if named else FAMILIES[dice.below(len(FAMILIES))];
    used: list[str] = [];
    nodes: list[Prefab] = [];
    gold = grand and (depth >= 2 or dice.chance(0.35));
    last: list[str] = pick_stretch(dice, "start", focus, used);
    previous = make_stretch(last[0], last[1]);
    nodes.append(previous);
    for index in range(dice.between(1, 2) if grand else 1) {
        last = pick_stretch(dice, "flow", focus, used);
        made = make_stretch(last[0], last[1]);
        nodes.append(made);
        previous +>:Next:+> made;
        previous = made;
    }
    keys = ["key_silver", "key_gold"] if gold else ["key_silver"];
    for key in keys {
        row = pick_stretch(dice, "hub", focus, used);
        hub = make_stretch(row[0], row[1]);
        nodes.append(hub);
        previous +>:Next:+> hub;
        tip = hub;
        for index in range(dice.between(1, 2)) {
            step = pick_stretch(dice, "flow", focus, used);
            made = make_stretch(step[0], step[1]);
            nodes.append(made);
            tip +>:Next:+> made;
            tip = made;
        }
        room = pick_stretch(dice, "keyroom", focus, used);
        made = make_stretch(room[0], room[1], key);
        nodes.append(made);
        tip +>:Next:+> made;
        previous = hub;
        for index in range(dice.between(1, 2)) {
            last = pick_stretch(dice, "flow", focus, used);
            made = make_stretch(last[0], last[1]);
            if index == 0 {
                made.locked = key;
            }
            nodes.append(made);
            previous +>:Next:+> made;
            previous = made;
        }
    }
    gated = gold or dice.chance(0.5);
    ending = pick_stretch(dice, "gate" if gated else "end", focus, used);
    made = make_stretch(ending[0], ending[1], keys[-1] if gated else "");
    nodes.append(made);
    previous +>:Next:+> made;
    for (number, prefab) in enumerate(nodes) {
        prefab.number = number;
        prefab.danger = danger;
    }
    return nodes;
}

impl derived_chain(dice: Stream, library: list[Piece]) -> list[Prefab] {
    begins = [piece for piece in library if piece.can_begin()];
    ends = [piece for piece in library if piece.can_end()];
    joins = [piece for piece in library if piece.can_join()];
    if not begins or not ends {
        raise ValueError(
            "The originals' stretches hold no start or no way out a passage can reach"
        );
    }
    first = begins[dice.below(len(begins))];
    others = [piece for piece in ends if piece.plan.spec != first.plan.spec];
    finals = others or ends;
    last = finals[dice.below(len(finals))];
    chain: list[Prefab] = [Derived(piece=first, role="start")];
    order = dice.order(len(joins));
    for index in order[:min(len(joins), dice.between(2, 3))] {
        chain.append(Derived(piece=joins[index], role="middle"));
    }
    chain.append(Derived(piece=last, role="end"));
    for (number, prefab) in enumerate(chain) {
        prefab.number = number;
        if number > 0 {
            chain[number - 1] +>:Next:+> prefab;
        }
    }
    return chain;
}

impl provision(casting: Casting, dice: Stream) {
    health = {"q1": "item_health", "q2": "item_health_large", "q3": "item_health"};
    ammo = {
        "q1": ["item_shells", "item_spikes", "item_rockets"],
        "q2": ["ammo_shells", "ammo_bullets", "ammo_grenades"],
        "q3": ["ammo_shells", "ammo_bullets", "ammo_rockets"],
    };
    armor = {"q1": "item_armor1", "q2": "item_armor_jacket", "q3": "item_armor_combat"};
    count = 0;
    owed = 0.0;
    extra: list[MapItem] = [];
    for item in casting.items {
        kind = item.fields.get("classname", "");
        if not kind.startswith("monster_") or "origin" not in item.fields {
            continue;
        }
        count += 1;
        game = item.fields.get("asset_game", "q1");
        origin = item.fields["origin"];
        if count % 2 == 0 or game == "q2" {
            extra.append(
                MapItem(
                    fields={
                        "classname": health.get(game, "item_health"),
                        "origin": origin,
                        "asset_game": game,
                    },
                ),
            );
        }
        if count % 3 == 0 {
            kinds = ammo.get(game, ammo["q1"]);
            extra.append(
                MapItem(
                    fields={
                        "classname": kinds[dice.below(len(kinds))],
                        "origin": origin,
                        "asset_game": game,
                    },
                ),
            );
        }
        stats = foe_stats(game, kind);
        cost = stats[1] * stats[0] / PROVISION_RATE * BUDGET_EXPOSURE;
        owed += max(0.0, cost - 12.0);
        words = origin.split();
        spot = 0;
        while owed >= 25.0 and len(words) == 3 {
            owed -= 25.0;
            spot += 1;
            shift = [[24.0, 0.0], [0.0, 24.0], [-24.0, 0.0], [0.0, -24.0]][spot % 4];
            near = str(int(float(words[0]) + shift[0]))
                + " "
                + str(int(float(words[1]) + shift[1]))
                + " "
                + words[2];
            extra.append(
                MapItem(
                    fields={
                        "classname": health.get(game, "item_health"),
                        "origin": near,
                        "asset_game": game,
                    },
                ),
            );
        }
        if cost >= 60.0 {
            extra.append(
                MapItem(
                    fields={
                        "classname": armor.get(game, "item_armor1"),
                        "origin": origin,
                        "asset_game": game,
                    },
                ),
            );
        }
        for _ in range(int(stats[0] // 250.0)) {
            kinds = ammo.get(game, ammo["q1"]);
            extra.append(
                MapItem(
                    fields={
                        "classname": kinds[dice.below(len(kinds))],
                        "origin": origin,
                        "asset_game": game,
                    },
                ),
            );
        }
    }
    if casting.start {
        at = casting.start;
        kit = [
            ["weapon_supershotgun", "q1"],
            ["weapon_nailgun", "q1"],
            ["weapon_grenadelauncher", "q1"],
            ["weapon_supershotgun", "q2"],
            ["weapon_machinegun", "q2"],
            ["weapon_grenadelauncher", "q2"],
        ];
        for arm in kit {
            extra.append(
                MapItem(
                    fields={
                        "classname": arm[0],
                        "origin": str(int(at[0])) + " " + str(int(at[1])) + " " + str(int(at[2])),
                        "asset_game": arm[1],
                    },
                ),
            );
        }
    }
    for item in extra {
        casting.items.append(item);
    }
}

impl settle_chain(chain: list[Prefab]) -> list[int] {
    lows = [1 << 30, 1 << 30, 1 << 30];
    highs = [-(1 << 30), -(1 << 30), -(1 << 30)];
    for (index, prefab) in enumerate(chain) {
        box = prefab_box(prefab);
        lows[0] = min(lows[0], box[0]);
        lows[1] = min(lows[1], box[1]);
        highs[0] = max(highs[0], box[2]);
        highs[1] = max(highs[1], box[3]);
        lows[2] = min(lows[2], prefab.oz + prefab.low);
        highs[2] = max(highs[2], prefab.oz + prefab.high);
        for box in prefab.route {
            lows[0] = min(lows[0], box[0]);
            lows[1] = min(lows[1], box[1]);
            highs[0] = max(highs[0], box[2]);
            highs[1] = max(highs[1], box[3]);
            lows[2] = min(lows[2], prefab.route_floor - 1);
            highs[2] = max(highs[2], prefab.route_floor + prefab.route_high * 2 + 1);
        }
        for loop in prefab.loops {
            for box in loop_boxes(prefab, loop) {
                lows[0] = min(lows[0], box[0]);
                lows[1] = min(lows[1], box[1]);
                highs[0] = max(highs[0], box[2]);
                highs[1] = max(highs[1], box[3]);
                lows[2] = min(lows[2], box[4]);
                highs[2] = max(highs[2], box[5]);
            }
        }
        port = prefab.via;
        before = [prefab <-:Next:<-][?:Prefab];
        if port is not None and before {
            parent = before[0];
            middle = port_middle(parent, port);
            passage = passage_box(
                prefab_point(parent, middle[0], middle[1]),
                prefab_direction(parent, port.face),
                prefab.gap,
                max(port.wide, prefab.enter.wide),
            );
            lows[0] = min(lows[0], passage[0]);
            lows[1] = min(lows[1], passage[1]);
            highs[0] = max(highs[0], passage[2]);
            highs[1] = max(highs[1], passage[3]);
            lows[2] = min(lows[2], parent.oz + port.floor + min(0, prefab.rise) - 1);
            highs[2] = max(
                highs[2],
                parent.oz
                    + port.floor
                    + max(0, prefab.rise)
                    + max(port.high, prefab.enter.high) * 2
                    + 1,
            );
        }
    }
    for prefab in chain {
        prefab.ox += PREFAB_MARGIN - lows[0];
        prefab.oy += PREFAB_MARGIN - lows[1];
        prefab.oz += PREFAB_MARGIN - lows[2];
        shift_x = PREFAB_MARGIN - lows[0];
        shift_y = PREFAB_MARGIN - lows[1];
        prefab.route = [
            [box[0] + shift_x, box[1] + shift_y, box[2] + shift_x, box[3] + shift_y]
            for box in prefab.route
        ];
        prefab.route_floor += PREFAB_MARGIN - lows[2];
        if prefab.route_door {
            prefab.route_door = [
                prefab.route_door[0] + float(shift_x if prefab.route_x else shift_y),
                prefab.route_door[1] + float(shift_y if prefab.route_x else shift_x),
                prefab.route_door[2] + float(shift_y if prefab.route_x else shift_x),
            ];
        }
    }
    return [
        highs[0] - lows[0] + 2 * PREFAB_MARGIN,
        highs[1] - lows[1] + 2 * PREFAB_MARGIN,
        highs[2] - lows[2] + 2 * PREFAB_MARGIN + VAULT_ROOM,
    ];
}

impl assemble_prefabs(
    seed: int, depth: int, notes: list[str], library: str = "derived", weaving: int = 2
) -> Assembly | None {
    dice = stream_for(seed, "prefabs");
    pieces: list[Piece] = [];
    if library == "derived" {
        pieces = derived_library(DERIVED_SOURCES, notes);
    }
    for attempt in range(ASSEMBLE_TRIES) {
        trial = dice.child("try", attempt);
        chain = derived_chain(trial.derive("chain"), pieces)
            if library == "derived"
            else prefab_chain(trial.derive("chain"), depth, attempt < ASSEMBLE_TRIES // 2);
        laid = chain[0] spawn Lay(dice=trial.derive("lay"));
        if not laid.fits or len(laid.laid) != len(chain) {
            notes.append("try " + str(attempt) + ": " + " | ".join(laid.notes));
            continue;
        }
        woven = library != "derived" and os.getenv("QP_PREFAB_NOWEAVE", "") != "1" and weaving > 0;
        if woven {
            laid.close_loops(chain, 2);
            for line in laid.notes {
                notes.append("try " + str(attempt) + ": " + line);
            }
        }
        size = settle_chain(chain);
        mass = Massing(nx=size[0], ny=size[1], nz=size[2]);
        build = Raising(mass=mass, dice=trial.derive("rise"), casting=Casting(), district=0);
        chain[0] spawn Raise(build=build);
        for prefab in chain {
            for loop in prefab.loops {
                build.loop_passage(prefab, loop);
            }
        }
        if library != "derived" {
            chain[0] spawn Pace(build=build, dice=trial.derive("pace"), depth=depth);
        }
        build.wire_cues();
        if woven {
            build.weave(chain, weaving > 1);
        }
        if library != "derived" and os.getenv("QP_PREFAB_NOVAULT", "") != "1" {
            build.vault(chain, trial.derive("vault"));
        }
        build.settle_liquids();
        build.settle_rocks();
        for line in build.notes {
            notes.append("try " + str(attempt) + ": " + line);
        }
        if not build.casting.start or not build.casting.exit_low {
            notes.append("try " + str(attempt) + ": no start or way out");
            continue;
        }
        dressing = dress(mass, build.spaces, trial.derive("dress"))
            if library != "derived"
            else Dressing();
        if library != "derived" {
            placed: list[list[float]] = [];
            for item in build.casting.items {
                if item.fields.get("classname", "") == "light" {
                    words = item.fields.get("origin", "").split();
                    placed.append([
                        float(words[0]),
                        float(words[1]),
                        float(words[2]),
                        float(item.fields.get("light", "200")),
                    ]);
                }
            }
            dark_floor_lamps(mass, build.spaces, dressing, placed, build.wet);
        }
        if library != "derived" {
            provision(build.casting, trial.derive("provision"));
        }
        titles = " > ".join([
            (prefab.source.split(":")[-1] + " " + prefab.title)
                if library != "derived"
                else prefab.title
            for prefab in chain
        ]);
        for prefab in chain {
            box = prefab_box(prefab);
            notes.append(
                "try "
                    + str(attempt)
                    + ": "
                    + prefab.title
                    + " at x "
                    + str(box[0] * 32)
                    + ".."
                    + str(box[2] * 32)
                    + " y "
                    + str(box[1] * 32)
                    + ".."
                    + str(box[3] * 32)
                    + " floor "
                    + str(prefab.oz * 16)
                    + " turn "
                    + str(prefab.turn)
                    + (" mirrored" if prefab.mirror else ""),
            );
        }
        notes.append(
            "try "
                + str(attempt)
                + ": "
                + titles
                + " in "
                + str(size[0])
                + "x"
                + str(size[1])
                + "x"
                + str(size[2])
                + " cells",
        );
        return Assembly(
            mass=mass,
            spaces=build.spaces,
            dressing=dressing,
            casting=build.casting,
            chain=chain,
            briefing=titles,
            notes=notes,
        );
    }
    return None;
}
