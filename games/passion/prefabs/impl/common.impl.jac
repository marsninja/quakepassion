impl stair(build: Raising, x: int, y: int, z: int, direction: int, steps: int, width: int) {
    for step in range(steps) {
        top = z + step + 1;
        if direction == 0 {
            build.solid(x + step, y, z, x + step + 1, y + width, top);
        } elif direction == 2 {
            build.solid(x - step, y, z, x - step + 1, y + width, top);
        } elif direction == 1 {
            build.solid(x, y + step, z, x + width, y + step + 1, top);
        } else {
            build.solid(x, y - step, z, x + width, y - step + 1, top);
        }
    }
}

impl apart(box: list[int], clear: list[list[int]]) -> bool {
    for other in clear {
        if box[0] < other[2] + 1
            and other[0] < box[2] + 1
            and box[1] < other[3] + 1
            and other[1] < box[3] + 1
        {
            return False;
        }
    }
    return True;
}

impl pillars(
    build: Raising,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    z0: int,
    z1: int,
    every: int,
    clear: list[list[int]],
) {
    for x in range(x0, x1, every) {
        for y in range(y0, y1, every) {
            if apart([x, y, x + 1, y + 1], clear) {
                build.solid(x, y, z0, x + 1, y + 1, z1);
            }
        }
    }
}

impl boulders(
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
    while placed < count and tries < count * 8 {
        tries += 1;
        wide = dice.between(1, 2);
        deep = dice.between(1, 2);
        side = dice.below(4);
        if side == 0 {
            rock_x = x0;
            rock_y = dice.between(y0, max(y0, y1 - deep));
        } elif side == 1 {
            rock_x = x1 - wide;
            rock_y = dice.between(y0, max(y0, y1 - deep));
        } elif side == 2 {
            rock_x = dice.between(x0, max(x0, x1 - wide));
            rock_y = y0;
        } else {
            rock_x = dice.between(x0, max(x0, x1 - wide));
            rock_y = y1 - deep;
        }
        box = [rock_x, rock_y, rock_x + wide, rock_y + deep];
        if not apart(box, clear) {
            continue;
        }
        build.solid(rock_x, rock_y, z, rock_x + wide, rock_y + deep, z + dice.between(2, 5));
        placed += 1;
    }
}

impl stalactites(
    build: Raising, dice: Stream, x0: int, y0: int, x1: int, y1: int, top: int, count: int
) {
    for index in range(count) {
        x = dice.between(x0, max(x0, x1 - 1));
        y = dice.between(y0, max(y0, y1 - 1));
        build.solid(x, y, top - dice.between(1, 4), x + 1, y + 1, top);
    }
}

impl niches(
    build: Raising,
    space: Space,
    line: int,
    start: int,
    finish: int,
    z: int,
    high: int,
    every: int,
    along_y: bool,
    out: int,
) -> list[list[float]] {
    found: list[list[float]] = [];
    for at in range(start, finish - 1, every) {
        if along_y {
            build.widen(space, line, at, z, line + 1, at + 2, z + high);
            found.append([float(line) + 0.5, float(at) + 1.0]);
        } else {
            build.widen(space, at, line, z, at + 2, line + 1, z + high);
            found.append([float(at) + 1.0, float(line) + 0.5]);
        }
    }
    return found;
}

impl key_item(key: str) -> str {
    return "item_key2" if key == "key_gold" else "item_key1";
}

impl key_ambush(
    build: Raising,
    key: str,
    x: float,
    y: float,
    z: int,
    side: int,
    floor: int,
    xs: list[int],
    foes: list[str],
) {
    ambush = build.name("ambush");
    build.put_at({"classname": key_item(key), "asset_game": "q1", "target": ambush}, x, y, z);
    for (index, at) in enumerate(xs) {
        closet = build.room(at, side + 1, floor, at + 3, side + 4, floor + 7);
        build.widen(closet, at, side, floor, at + 3, side + 1, floor + 6);
        build.rising_door(
            float(at),
            float(side),
            float(floor),
            float(at + 3),
            float(side + 1),
            float(floor + 6),
            {"targetname": ambush, "wait": "-1"},
        );
        build.foe(float(at) + 1.5, float(side) + 2.5, floor, foes[index % len(foes)], 270.0);
    }
}

impl ring_path(x0: int, y0: int, x1: int, y1: int, width: int) -> list[list[int]] {
    found: list[list[int]] = [];
    for x in range(x0, x1 - width) {
        found.append([x, y0, x + 1, y0 + width, 3]);
    }
    for y in range(y0, y1 - width) {
        found.append([x1 - width, y, x1, y + 1, 0]);
    }
    for x in range(x1 - 1, x0 + width - 1, -1) {
        found.append([x, y1 - width, x + 1, y1, 1]);
    }
    for y in range(y1 - 1, y0 + width - 1, -1) {
        found.append([x0, y, x0 + width, y + 1, 2]);
    }
    return found;
}

impl spiral(
    build: Raising,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    z: int,
    steps: int,
    width: int,
    landing: int,
    start: int = 0,
) -> list[list[int]] {
    path = ring_path(x0, y0, x1, y1, width);
    lap = len(path);
    for step in range(steps) {
        cell = path[(start + step) % lap];
        top = z + step + 1;
        build.solid(cell[0], cell[1], max(z, top - 3), cell[2], cell[3], top);
    }
    found: list[list[int]] = [];
    top = z + steps;
    for index in range(landing) {
        cell = path[(start + steps + index) % lap];
        build.solid(cell[0], cell[1], top - 1, cell[2], cell[3], top);
        found.append(cell);
    }
    return found;
}

impl ring_landing(
    x0: int, y0: int, x1: int, y1: int, width: int, steps: int, landing: int
) -> list[float] {
    path = ring_path(x0, y0, x1, y1, width);
    lap = len(path);
    face = path[steps % lap][4];
    for index in range(landing) {
        if path[(steps + index) % lap][4] != face {
            return [];
        }
    }
    cell = path[(steps + landing // 2) % lap];
    along = float(cell[0]) + 0.5 if face % 2 == 1 else float(cell[1]) + 0.5;
    return [float(face), along];
}

impl gate_into(
    build: Raising,
    dice: Stream,
    enter: Port,
    long: int,
    wide: int,
    wall: int,
    low: int,
    tall: int,
    key: str,
    sky: bool = False,
) -> Space {
    middle = wide // 2;
    hall = build.room(1, 1, 0, wall, wide - 1, 10, variant=dice.below(3));
    room = build.room(wall + 1, 1, low, long - 1, wide - 1, tall, variant=dice.below(3), sky=sky);
    if low < 0 {
        build.level(room, 0);
    }
    build.doorway(hall, enter);
    build.widen(room, wall, middle - 2, 0, wall + 1, middle + 2, 8);
    if key {
        build.rising_door(
            float(wall),
            float(middle - 2),
            0.0,
            float(wall + 1),
            float(middle + 2),
            8.0,
            {"key": key, "wait": "-1"},
        );
    }
    return room;
}

impl lift(build: Raising, x0: int, y0: int, x1: int, y1: int, bottom: int, top: int) {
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
}
