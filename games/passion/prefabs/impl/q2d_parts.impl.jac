impl wall_x(
    build: Raising,
    space: Space,
    x: int,
    y0: int,
    y1: int,
    z0: int,
    z1: int,
    gaps: list[list[int]] | None = None,
    sill: int = 1,
    door: int = 8,
) {
    build.solid(x, y0, z0, x + 1, y1, z1);
    for gap in (gaps or []) {
        build.widen(space, x, gap[0], z0 + sill, x + 1, gap[1], min(z1, z0 + sill + door));
    }
}

impl wall_y(
    build: Raising,
    space: Space,
    y: int,
    x0: int,
    x1: int,
    z0: int,
    z1: int,
    gaps: list[list[int]] | None = None,
    sill: int = 1,
    door: int = 8,
) {
    build.solid(x0, y, z0, x1, y + 1, z1);
    for gap in (gaps or []) {
        build.widen(space, gap[0], y, z0 + sill, gap[1], y + 1, min(z1, z0 + sill + door));
    }
}

impl chamber(
    build: Raising,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    z: int,
    z1: int,
    face: int,
    at: int,
    high: int = 7,
    mouth: int = 3,
) -> Space {
    high = min(high, z1 - z);
    build.solid(x0, y0, z, x1, y1, z1);
    room = build.room(x0 + 1, y0 + 1, z, x1 - 1, y1 - 1, z + high);
    if face == 0 {
        build.widen(room, x1 - 1, at, z + 1, x1, at + mouth, z + high);
    } elif face == 2 {
        build.widen(room, x0, at, z + 1, x0 + 1, at + mouth, z + high);
    } elif face == 1 {
        build.widen(room, at, y1 - 1, z + 1, at + mouth, y1, z + high);
    } else {
        build.widen(room, at, y0, z + 1, at + mouth, y0 + 1, z + high);
    }
    return room;
}

impl step_way(build: Raising, prefab: Prefab, port: Port, depth: int = 3) {
    lo = int(port.along - float(port.wide) * 0.5) - 1;
    hi = lo + port.wide + 2;
    z = port.floor;
    if port.face == 0 {
        build.solid(prefab.long - 1 - depth, lo, z - 1, prefab.long - 1, hi, z);
    } elif port.face == 2 {
        build.solid(1, lo, z - 1, 1 + depth, hi, z);
    } elif port.face == 1 {
        build.solid(lo, prefab.wide - 1 - depth, z - 1, hi, prefab.wide - 1, z);
    } else {
        build.solid(lo, 1, z - 1, hi, 1 + depth, z);
    }
}

impl step_ways(build: Raising, prefab: Prefab, floor: int = 1, depth: int = 3) {
    if prefab.via is not None and prefab.enter.floor == floor {
        step_way(build, prefab, prefab.enter, depth);
    }
    for port in prefab.taken {
        if port.floor == floor {
            step_way(build, prefab, port, depth);
        }
    }
}
