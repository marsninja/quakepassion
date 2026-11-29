impl open_ways(build: Raising, space: Space, prefab: Prefab) {
    if prefab.via is not None {
        build.doorway(space, prefab.enter);
    }
    for port in prefab.taken {
        build.doorway(space, port);
    }
}

impl taken_way(prefab: Prefab, index: int) -> bool {
    return index in prefab.taken_index;
}

impl charges(build: Raising, cue: Cue, points: list[list[float]], gap: float = 0.3) {
    for (index, point) in enumerate(points) {
        late = build.delay(gap * float(index + 1));
        cue +>:Fires:+> late;
        late +>:Fires:+> build.explosion(point[0], point[1], point[2]);
    }
}

impl sparking(build: Raising, seconds: float, x: float, y: float, z: float, direction: int) {
    build.timer(seconds) +>:Fires:+> build.sparks(x, y, z, direction);
}

impl shelling(build: Raising, seconds: float, points: list[list[float]]) {
    clock = build.timer(seconds);
    charges(build, clock, points, 0.35);
}

impl hurting(
    build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, damage: int
) {
    build.put_box(
        {"classname": "trigger_hurt", "dmg": str(damage)}, x0, y0, z0, x1, y1, z1, "trigger"
    );
}

impl stash(build: Raising, line: int, at: int, z: int, along_y: bool, out: int, item: str) {
    near = line - 1 if out > 0 else line;
    lo = line - 3 if out > 0 else line;
    hi = line if out > 0 else line + 3;
    inner_lo = lo if out > 0 else lo + 1;
    inner_hi = hi - 1 if out > 0 else hi;
    if along_y {
        build.room(lo, at, z, hi, at + 2, z + 4);
        build.breakable(
            float(near), float(at), float(z), float(near + 1), float(at + 2), float(z + 4), 15
        );
        build.secret(
            float(inner_lo), float(at), float(z), float(inner_hi), float(at + 2), float(z + 3)
        );
        build.supply(float(inner_lo + inner_hi) * 0.5, float(at) + 1.0, z, item, "q2");
    } else {
        build.room(at, lo, z, at + 2, hi, z + 4);
        build.breakable(
            float(at), float(near), float(z), float(at + 2), float(near + 1), float(z + 4), 15
        );
        build.secret(
            float(at), float(inner_lo), float(z), float(at + 2), float(inner_hi), float(z + 3)
        );
        build.supply(float(at) + 1.0, float(inner_lo + inner_hi) * 0.5, z, item, "q2");
    }
}

impl crate_pile(build: Raising, x: int, y: int, z: int, direction: int, count: int) {
    for index in range(count) {
        cx = x + (index * 2 if direction == 0 else (-index * 2 if direction == 2 else 0));
        cy = y + (index * 2 if direction == 1 else (-index * 2 if direction == 3 else 0));
        high = 2 + index % 2;
        build.breakable(
            float(cx), float(cy), float(z), float(cx + 2), float(cy + 2), float(z + high), 10
        );
    }
}

impl port_door(build: Raising, prefab: Prefab, port: Port, cue: Cue) {
    low = port.along - float(port.wide) * 0.5;
    high = port.along + float(port.wide) * 0.5;
    fields = {"wait": "-1"};
    top = float(port.floor + port.high);
    if port.face == 0 {
        build.rising_door(
            float(prefab.long - 1), low, float(port.floor), float(prefab.long), high, top, fields
        );
    } elif port.face == 1 {
        build.rising_door(
            low, float(prefab.wide - 1), float(port.floor), high, float(prefab.wide), top, fields
        );
    } elif port.face == 3 {
        build.rising_door(low, 0.0, float(port.floor), high, 1.0, top, fields);
    } else {
        build.rising_door(0.0, low, float(port.floor), 1.0, high, top, fields);
    }
    cue +>:Fires:+> build.cue([fields], "door");
}

impl squad(build: Raising, cue: Cue, spots: list[list[float]], kinds: list[str], angle: float) {
    crew = build.waiting();
    cue +>:Fires:+> crew;
    for (index, spot) in enumerate(spots) {
        build.foe(spot[0], spot[1], int(spot[2]), kinds[index % len(kinds)], angle, waits=crew);
    }
}

impl keep_box(build: Raising, space: Space, x0: int, y0: int, x1: int, y1: int, z: int) {
    for y in range(y0, y1) {
        for x in range(x0, x1) {
            build.keep(space, x, y, z);
        }
    }
}

impl plat(build: Raising, space: Space, x0: int, y0: int, x1: int, y1: int, bottom: int, top: int) {
    build.put_box(
        {"classname": "func_plat", "height": str((top - bottom) * 16), "speed": "200"},
        float(x0),
        float(y0),
        float(top) - 0.5,
        float(x1),
        float(y1),
        float(top),
        kit_of(build.district).step,
    );
    keep_box(build, space, x0 - 1, y0 - 1, x1 + 1, y1 + 1, top);
    keep_box(build, space, x0 - 1, y0 - 1, x1 + 1, y1 + 1, bottom);
}

impl laser(
    build: Raising, x: float, y: float, z: float, tx: float, ty: float, tz: float, on: bool = True
) -> Cue {
    aim = build.name("aim" + str(len(build.casting.items)));
    build.put_point({"classname": "info_notnull", "targetname": aim}, tx, ty, tz, "q2");
    fields = {
        "classname": "target_laser",
        "target": aim,
        "spawnflags": "1" if on else "0",
        "dmg": "8",
    };
    build.put_point(fields, x, y, z, "q2");
    return build.cue([fields], "laser");
}

impl quake(build: Raising, x: float, y: float, z: float, seconds: int) -> Cue {
    fields = {"classname": "target_earthquake", "count": str(seconds), "speed": "150"};
    build.put_point(fields, x, y, z, "q2");
    return build.cue([fields], "quake");
}

impl key_doors(build: Raising, x0: float, y0: float, y1: float, key: str) {
    half = (y0 + y1) * 0.5;
    build.rising_door(x0, y0, 0.0, x0 + 1.0, half, 8.0, {"key": key, "wait": "-1"});
    build.rising_door(x0, half, 0.0, x0 + 1.0, y1, 8.0, {"key": key, "wait": "-1"});
}
