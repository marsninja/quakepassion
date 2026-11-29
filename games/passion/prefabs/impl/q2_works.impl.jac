impl deck(build: Raising, x0: int, y0: int, x1: int, y1: int, z: int) {
    build.solid(x0, y0, z - 1, x1, y1, z);
}

impl keep_box(build: Raising, space: Space, x0: int, y0: int, x1: int, y1: int, z: int) {
    for x in range(x0, x1) {
        for y in range(y0, y1) {
            build.keep(space, x, y, z);
        }
    }
}

impl sparking(build: Raising, x: float, y: float, z: float, direction: int, seconds: float) {
    build.timer(seconds) +>:Fires:+> build.sparks(x, y, z, direction);
}

impl blast_chain(build: Raising, cue: Cue, points: list[list[float]], step: float) -> Cue {
    last = cue;
    for at in points {
        late = build.delay(step);
        last +>:Fires:+> late;
        late +>:Fires:+> build.explosion(at[0], at[1], at[2]);
        last = late;
    }
    return last;
}

impl stash(
    build: Raising, x0: int, y0: int, z: int, direction: int, item: str, high: int = 7
) -> Cue {
    build.solid(x0, y0, z, x0 + 4, y0 + 4, z + high);
    panel = [x0 + 3, y0 + 1, x0 + 4, y0 + 3];
    if direction == 2 {
        panel = [x0, y0 + 1, x0 + 1, y0 + 3];
    } elif direction == 1 {
        panel = [x0 + 1, y0 + 3, x0 + 3, y0 + 4];
    } elif direction == 3 {
        panel = [x0 + 1, y0, x0 + 3, y0 + 1];
    }
    closet = build.room(x0 + 1, y0 + 1, z, x0 + 3, y0 + 3, z + 4);
    build.widen(closet, panel[0], panel[1], z, panel[2], panel[3], z + 4);
    broken = build.breakable(
        float(panel[0]),
        float(panel[1]),
        float(z),
        float(panel[2]),
        float(panel[3]),
        float(z + 4),
        20,
    );
    build.secret(
        float(x0 + 1), float(y0 + 1), float(z), float(x0 + 3), float(y0 + 3), float(z + 3)
    );
    build.supply(float(x0) + 2.0, float(y0) + 2.0, z, item, "q2");
    return broken;
}

impl squad(build: Raising, cue: Cue, spots: list[list[float]], kinds: list[str], angle: float) {
    held = build.waiting();
    cue +>:Fires:+> held;
    for (index, at) in enumerate(spots) {
        build.foe(at[0], at[1], int(at[2]), kinds[index % len(kinds)], angle, waits=held);
    }
}

impl held_door(
    build: Raising,
    prefab: Prefab,
    port: Port,
    cue: Cue,
    hint: str = "This door is opened elsewhere",
) {
    low = port.along - float(port.wide) * 0.5;
    high = port.along + float(port.wide) * 0.5;
    top = float(port.floor + port.high);
    floor = float(port.floor);
    fields = {"wait": "-1"};
    if port.face == 0 {
        build.rising_door(
            float(prefab.long - 1), low, floor, float(prefab.long), high, top, fields
        );
        near = [float(prefab.long - 3), low, float(prefab.long - 1), high];
    } elif port.face == 1 {
        build.rising_door(
            low, float(prefab.wide - 1), floor, high, float(prefab.wide), top, fields
        );
        near = [low, float(prefab.wide - 3), high, float(prefab.wide - 1)];
    } elif port.face == 3 {
        build.rising_door(low, 0.0, floor, high, 1.0, top, fields);
        near = [low, 1.0, high, 3.0];
    } else {
        build.rising_door(0.0, low, floor, 1.0, high, top, fields);
        near = [1.0, low, 3.0, high];
    }
    cue +>:Fires:+> build.cue([fields], "door");
    if hint {
        build.touch(near[0], near[1], floor, near[2], near[3], floor + 6.0, False, hint);
    }
}

impl rounds(build: Raising, kind: str, points: list[list[float]], z: int) {
    build.foe(points[0][0], points[0][1], z, kind, 0.0, patrol=points);
}

impl beamed(
    build: Raising,
    cue: Cue,
    x0: int,
    y0: int,
    z0: int,
    kind: str,
    tx: float,
    ty: float,
    tz: int,
    angle: float,
) {
    cue +>:Fires:+> build.summon(x0, y0, z0, kind, tx, ty, tz, angle);
    cue +>:Fires:+> build.sparks(tx, ty, float(tz) + 0.5, 0);
}

impl hidden_closet(
    build: Raising, x0: int, y0: int, z: int, direction: int, item: str, high: int = 7
) -> Cue {
    build.solid(x0, y0, z, x0 + 4, y0 + 4, z + high);
    panel = [x0 + 3, y0 + 1, x0 + 4, y0 + 3];
    if direction == 2 {
        panel = [x0, y0 + 1, x0 + 1, y0 + 3];
    } elif direction == 1 {
        panel = [x0 + 1, y0 + 3, x0 + 3, y0 + 4];
    } elif direction == 3 {
        panel = [x0 + 1, y0, x0 + 3, y0 + 1];
    }
    closet = build.room(x0 + 1, y0 + 1, z, x0 + 3, y0 + 3, z + 4);
    build.widen(closet, panel[0], panel[1], z, panel[2], panel[3], z + 4);
    build.secret_door(
        float(panel[0]),
        float(panel[1]),
        float(z),
        float(panel[2]),
        float(panel[3]),
        float(z + 4),
        (direction + 2) % 4,
    );
    build.supply(float(x0) + 2.0, float(y0) + 2.0, z, item, "q2");
    return build.secret(
        float(x0 + 1), float(y0 + 1), float(z), float(x0 + 3), float(y0 + 3), float(z + 3)
    );
}

impl shatter_row(
    build: Raising,
    cue: Cue,
    panes: list[list[float]],
    inside: list[list[float]],
    kinds: list[str],
    angle: float,
    step: float,
    deaths: Cue | None = None,
) -> Cue {
    last = cue;
    for (index, pane) in enumerate(panes) {
        late = build.delay(step);
        last +>:Fires:+> late;
        late +>:Fires:+> build.breakable(pane[0], pane[1], pane[2], pane[3], pane[4], pane[5], 10);
        late +>:Fires:+> build.explosion(
            (pane[0] + pane[3]) * 0.5, (pane[1] + pane[4]) * 0.5, pane[2] + 1.0
        );
        held = build.waiting();
        late +>:Fires:+> held;
        at = inside[index];
        build.foe(at[0], at[1], int(at[2]), kinds[index % len(kinds)], angle, waits=held);
        if deaths is not None {
            held +>:Fires:+> deaths;
        }
        last = late;
    }
    return last;
}

impl laser_burst(
    build: Raising, cue: Cue, x: float, y: float, z: float, direction: int, seconds: float
) {
    fields = {"classname": "target_laser", "angle": str(build.facing(direction)), "dmg": "4"};
    build.put_point(fields, x, y, z, "q2");
    beam = build.cue([fields], "laser");
    cue +>:Fires:+> beam;
    late = build.delay(seconds);
    cue +>:Fires:+> late;
    late +>:Fires:+> beam;
}

impl key_taken(build: Raising, key: str, x: float, y: float, z: int) -> Cue {
    fields = {"classname": key_item(key), "asset_game": "q1"};
    build.put_at(fields, x, y, z);
    return build.cue([fields], "key");
}

impl closets(build: Raising, cue: Cue, side: int, floor: int, xs: list[int], foes: list[str]) {
    doors: list[dict[str, str]] = [];
    for (index, at) in enumerate(xs) {
        closet = build.room(at, side + 1, floor, at + 3, side + 4, floor + 7);
        build.widen(closet, at, side, floor, at + 3, side + 1, floor + 6);
        fields = {"wait": "-1"};
        build.rising_door(
            float(at),
            float(side),
            float(floor),
            float(at + 3),
            float(side + 1),
            float(floor + 6),
            fields,
        );
        doors.append(fields);
        build.foe(float(at) + 1.5, float(side) + 2.5, floor, foes[index % len(foes)], 270.0);
    }
    cue +>:Fires:+> build.cue(doors, "closets");
}

impl splashing(build: Raising, x: float, y: float, z: float, seconds: float) {
    fields = {"classname": "target_splash", "angle": "-1", "count": "24", "sounds": "2"};
    build.put_point(fields, x, y, z, "q2");
    build.timer(seconds) +>:Fires:+> build.cue([fields], "spray");
}

impl barrels(
    build: Raising,
    dice: Stream,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    z: int,
    count: int,
    clear: list[list[int]],
) {
    placed = 0;
    tries = 0;
    while placed < count and tries < count * 10 {
        tries += 1;
        if x1 - x0 < 6 or y1 - y0 < 6 {
            break;
        }
        x = dice.between(x0 + 2, x1 - 4);
        y = dice.between(y0 + 2, y1 - 4);
        box = [x, y, x + 2, y + 2];
        clash = False;
        for other in clear {
            if box[0] < other[2] + 2
                and other[0] < box[2] + 2
                and box[1] < other[3] + 2
                and other[1] < box[3] + 2
            {
                clash = True;
            }
        }
        if clash {
            continue;
        }
        clear.append(box);
        build.breakable(
            float(x),
            float(y),
            float(z),
            float(x + 2),
            float(y + 2),
            float(z + dice.between(2, 3)),
            10,
        );
        placed += 1;
    }
}

impl pad_to(build: Raising, x: float, y: float, z: int, lx: float, ly: float, lz: int) {
    top = float(max(z, lz)) * 16.0 + 96.0;
    rise = top - (float(z) * 16.0 + 22.0);
    fall = max(1.0, top + 3.0 - (float(lz) * 16.0 + 24.0));
    share = 1.0 / (1.0 + math.sqrt(fall / 400.0) / math.sqrt(rise / 400.0));
    build.jump_pad(x, y, z, x + (lx - x) * share, y + (ly - y) * share, lz);
}

impl hurting(
    build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, damage: int
) {
    build.put_box(
        {"classname": "trigger_hurt", "dmg": str(damage), "asset_game": "q2"},
        x0,
        y0,
        z0,
        x1,
        y1,
        z1,
        "trigger",
    );
}
