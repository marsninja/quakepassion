def cross_wall(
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
);
def long_wall(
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
);
def sunken(build: Raising, space: Space, x0: int, y0: int, x1: int, y1: int, z: int, tiers: int);
def flooded_way(
    build: Raising, x0: int, y0: int, x1: int, y1: int, bottom: int, top: int, code: int
) -> Space;
def ridged_bed(build: Raising, x0: int, y0: int, x1: int, y1: int, bottom: int, every: int);
