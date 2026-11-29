impl slab(build: Raising, x0: int, y0: int, x1: int, y1: int, z: int, thick: int = 1) {
    build.solid(x0, y0, z - thick, x1, y1, z);
}

impl keep_box(build: Raising, space: Space, x0: int, y0: int, x1: int, y1: int, z: int) {
    for y in range(y0, y1) {
        for x in range(x0, x1) {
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

impl lava(
    build: Raising,
    x0: int,
    y0: int,
    z0: int,
    x1: int,
    y1: int,
    z1: int,
    damage: int = 20,
    steps: bool = True,
) -> Space {
    space = build.pool(x0, y0, z0, x1, y1, z1, 4, False, steps);
    hurt(build, float(x0), float(y0), float(z0), float(x1), float(y1), float(z1) - 1.0, damage);
    return space;
}

impl hint(
    build: Raising,
    x0: float,
    y0: float,
    z0: float,
    x1: float,
    y1: float,
    z1: float,
    first: str,
    later: str,
    seconds: float,
    last: str = "",
) -> Cue {
    seen = build.touch(x0, y0, z0, x1, y1, z1, True, first);
    then = build.delay(seconds);
    then.items[0]["message"] = later;
    seen +>:Fires:+> then;
    if last {
        after = build.delay(seconds);
        after.items[0]["message"] = last;
        then +>:Fires:+> after;
    }
    return seen;
}

impl wake_later(build: Raising, cue: Cue, seconds: float) -> Cue {
    late = build.delay(seconds);
    cue +>:Fires:+> late;
    foes = build.waiting();
    late +>:Fires:+> foes;
    return foes;
}

impl pad(
    build: Raising,
    space: Space,
    x: float,
    y: float,
    z: int,
    tx: float,
    ty: float,
    tz: int,
    kx0: int,
    ky0: int,
    kx1: int,
    ky1: int,
) {
    build.jump_pad(x, y, z, tx, ty, tz);
    keep_box(build, space, kx0, ky0, kx1, ky1, tz);
}

impl flying_stair(
    build: Raising, x: int, y: int, z: int, direction: int, steps: int, width: int, thick: int = 2
) {
    for step in range(steps) {
        top = z + step + 1;
        low = max(z, top - thick);
        if direction == 0 {
            build.solid(x + step, y, low, x + step + 1, y + width, top);
        } elif direction == 2 {
            build.solid(x - step, y, low, x - step + 1, y + width, top);
        } elif direction == 1 {
            build.solid(x, y + step, low, x + width, y + step + 1, top);
        } else {
            build.solid(x, y - step, low, x + width, y - step + 1, top);
        }
    }
}

impl sliding_pair(
    build: Raising, x: int, y0: int, y1: int, z0: int, z1: int, fired: bool = False
) -> Cue {
    kit = kit_of(build.district);
    split = (y0 + y1) // 2;
    items: list[dict[str, str]] = [];
    for side in [0, 1] {
        lo = y0 if side == 0 else split;
        hi = split if side == 0 else y1;
        fields = {
            "classname": "func_door",
            "angle": str(build.facing(3 if side == 0 else 1)),
            "speed": "160",
            "wait": "3",
            "lip": "4",
        };
        if fired {
            fields["wait"] = "-1";
        }
        build.put_box(
            fields, float(x), float(lo), float(z0), float(x + 1), float(hi), float(z1), kit.door
        );
        reach = hi - lo;
        if side == 0 {
            build.rock_round(
                float(x), float(lo - reach), float(z0), float(x + 1), float(lo), float(z1)
            );
        } else {
            build.rock_round(
                float(x), float(hi), float(z0), float(x + 1), float(hi + reach), float(z1)
            );
        }
        build.casting.doors += 1;
        items.append(fields);
    }
    return build.cue(items if fired else [], "doors");
}

impl columns(build: Raising, spots: list[list[int]], z0: int, z1: int) {
    for spot in spots {
        build.solid(spot[0], spot[1], z0, spot[0] + 1, spot[1] + 1, z1);
    }
}

impl slab_except(build: Raising, x0: int, y0: int, x1: int, y1: int, z: int, hole: list[int]) {
    if not hole or hole[2] <= x0 or x1 <= hole[0] or hole[3] <= y0 or y1 <= hole[1] {
        slab(build, x0, y0, x1, y1, z);
        return;
    }
    hx0 = max(x0, hole[0]);
    hy0 = max(y0, hole[1]);
    hx1 = min(x1, hole[2]);
    hy1 = min(y1, hole[3]);
    if x0 < hx0 {
        slab(build, x0, y0, hx0, y1, z);
    }
    if hx1 < x1 {
        slab(build, hx1, y0, x1, y1, z);
    }
    if y0 < hy0 {
        slab(build, hx0, y0, hx1, hy0, z);
    }
    if hy1 < y1 {
        slab(build, hx0, hy1, hx1, y1, z);
    }
}

impl keep_frame(build: Raising, space: Space, x0: int, y0: int, x1: int, y1: int, z: int) {
    for x in range(x0, x1) {
        build.keep(space, x, y0, z);
        build.keep(space, x, y1 - 1, z);
    }
    for y in range(y0 + 1, y1 - 1) {
        build.keep(space, x0, y, z);
        build.keep(space, x1 - 1, y, z);
    }
}

impl lava_stones(
    build: Raising,
    x0: int,
    x1: int,
    y0: int,
    y1: int,
    z0: int,
    z1: int,
    lane0: int,
    lane1: int,
    damage: int = 30,
) -> list[int] {
    stones: list[int] = [];
    x = x0;
    while x < x1 {
        if (x - x0) % 3 == 0 or x + 1 >= x1 {
            lava(build, x, y0, z0, x + 1, y1, z1, damage, False);
            x += 1;
        } else {
            stones.append(x);
            if y0 < lane0 {
                lava(build, x, y0, z0, x + 2, lane0, z1, damage, False);
            }
            if lane1 < y1 {
                lava(build, x, lane1, z0, x + 2, y1, z1, damage, False);
            }
            x += 2;
        }
    }
    return stones;
}

impl pad_to(
    build: Raising,
    space: Space,
    x: float,
    y: float,
    z: int,
    lx: float,
    ly: float,
    lz: int,
    kx0: int,
    ky0: int,
    kx1: int,
    ky1: int,
) {
    top = float(max(z, lz)) * 16.0 + 96.0;
    rise = math.sqrt(top - float(z) * 16.0);
    fall = math.sqrt(top - float(lz) * 16.0);
    share = rise / (rise + fall);
    build.jump_pad(x, y, z, x + (lx - x) * share, y + (ly - y) * share, lz);
    keep_box(build, space, kx0, ky0, kx1, ky1, lz);
}
