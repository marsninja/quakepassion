impl deck(build: Raising, x0: int, y0: int, x1: int, y1: int, z: int, thick: int = 2) {
    build.solid(x0, y0, z - thick, x1, y1, z);
}

impl keep_box(build: Raising, space: Space, x0: int, y0: int, x1: int, y1: int, z: int) {
    for x in range(x0, x1) {
        for y in range(y0, y1) {
            build.keep(space, x, y, z);
        }
    }
}

impl hurt(
    build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, damage: int
) {
    build.put_box(
        {"classname": "trigger_hurt", "dmg": str(damage)}, x0, y0, z0, x1, y1, z1, "trigger"
    );
}

impl void_floor(
    build: Raising,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    z: int,
    tx: float,
    ty: float,
    tz: int,
    angle: float,
    every: int = 10,
    damage: int = 8,
) {
    hurt(build, float(x0), float(y0), float(z), float(x1), float(y1), float(z) + 2.0, damage);
    middle = float(y0 + y1) * 0.5;
    count = max(1, (x1 - x0) // every);
    for index in range(count) {
        x = float(x0) + float(x1 - x0) * (float(index) + 0.5) / float(count);
        build.teleporter(x, middle, z, tx, ty, tz, angle);
    }
}

impl throw(
    build: Raising,
    space: Space,
    x: float,
    y: float,
    z: int,
    lx: float,
    ly: float,
    lz: int,
    lip: list[int] | None = None,
    land: list[int] | None = None,
) {
    top = max(z, lz);
    up = math.sqrt(float((top - z) * 16 + 74));
    down = math.sqrt(float((top - lz) * 16 + 72));
    part = up / (up + down);
    build.jump_pad(x, y, z, x + (lx - x) * part, y + (ly - y) * part, lz);
    if lip is not None and lip {
        keep_box(build, space, lip[0], lip[1], lip[2], lip[3], z);
    }
    if land is not None and land {
        keep_box(build, space, land[0], land[1], land[2], land[3], lz);
    }
}

impl void_pads(
    build: Raising,
    space: Space,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    z: int,
    pads: list[list[float]],
    keeps: list[list[int]],
) {
    hurt(build, float(x0), float(y0), float(z), float(x1), float(y1), float(z) + 2.0, 8);
    for spot in pads {
        throw(build, space, spot[0], spot[1], z, spot[2], spot[3], int(spot[4]), None, None);
    }
    for box in keeps {
        keep_box(build, space, box[0], box[1], box[2], box[3], box[4]);
    }
}

impl wake_later(build: Raising, touched: Cue, seconds: float) -> Cue {
    late = build.delay(seconds);
    touched +>:Fires:+> late;
    woken = build.waiting();
    late +>:Fires:+> woken;
    return woken;
}

impl flying_stair(
    build: Raising, x: int, y: int, z: int, direction: int, steps: int, width: int, thick: int = 2
) {
    for step in range(steps) {
        top = z + step + 1;
        at_x = x + step if direction == 0 else (x - step if direction == 2 else x);
        at_y = y + step if direction == 1 else (y - step if direction == 3 else y);
        x1 = at_x + (1 if direction % 2 == 0 else width);
        y1 = at_y + (width if direction % 2 == 0 else 1);
        build.solid(at_x, at_y, top - thick, x1, y1, top);
    }
}

impl columns(build: Raising, spots: list[list[int]], z0: int, z1: int) {
    for spot in spots {
        build.solid(spot[0], spot[1], z0, spot[0] + 1, spot[1] + 1, z1);
    }
}

impl hint(
    build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, message: str
) -> Cue {
    return build.touch(x0, y0, z0, x1, y1, z1, True, message);
}

impl floor_slab(
    build: Raising,
    space: Space,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    z: int,
    holes: list[list[int]],
    thick: int = 2,
) {
    build.solid(x0, y0, z - thick, x1, y1, z);
    for hole in holes {
        build.widen(space, hole[0], hole[1], z - thick, hole[2], hole[3], z);
    }
}

impl slide_door(
    build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, direction: int
) {
    build.put_box(
        {
            "classname": "func_door",
            "angle": str(build.facing(direction)),
            "speed": "160",
            "wait": "3",
            "lip": "4",
        },
        x0,
        y0,
        z0,
        x1,
        y1,
        z1,
        kit_of(build.district).door,
    );
    build.casting.doors += 1;
}
