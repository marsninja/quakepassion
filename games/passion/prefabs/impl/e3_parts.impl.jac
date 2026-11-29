impl cross_wall(
    build: Raising,
    x: int,
    y0: int,
    y1: int,
    z: int,
    top: int,
    at: int,
    wide: int = 4,
    high: int = 7,
    sill: int = 1,
) {
    build.solid(x, y0, z, x + 1, at, top);
    build.solid(x, at + wide, z, x + 1, y1, top);
    if z + high < top {
        build.solid(x, at, z + high, x + 1, at + wide, top);
    }
    if sill > 0 {
        build.solid(x, at, z, x + 1, at + wide, z + sill);
    }
}

impl long_wall(
    build: Raising,
    y: int,
    x0: int,
    x1: int,
    z: int,
    top: int,
    at: int,
    wide: int = 4,
    high: int = 7,
    sill: int = 1,
) {
    build.solid(x0, y, z, at, y + 1, top);
    build.solid(at + wide, y, z, x1, y + 1, top);
    if z + high < top {
        build.solid(at, y, z + high, at + wide, y + 1, top);
    }
    if sill > 0 {
        build.solid(at, y, z, at + wide, y + 1, z + sill);
    }
}

impl sunken(build: Raising, space: Space, x0: int, y0: int, x1: int, y1: int, z: int, tiers: int) {
    for tier in range(tiers) {
        build.widen(space, x0 + tier, y0 + tier, z - tier - 1, x1 - tier, y1 - tier, z - tier);
    }
}

impl flooded_way(
    build: Raising, x0: int, y0: int, x1: int, y1: int, bottom: int, top: int, code: int
) -> Space {
    return build.pool(x0, y0, bottom, x1, y1, top, code, True, False);
}

impl ridged_bed(build: Raising, x0: int, y0: int, x1: int, y1: int, bottom: int, every: int) {
    high = False;
    for x in range(x0, x1, every) {
        if high {
            build.solid(x, y0, bottom, min(x + every, x1), y1, bottom + 1);
        }
        high = not high;
    }
}
