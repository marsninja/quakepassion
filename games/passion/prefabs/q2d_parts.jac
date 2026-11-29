def wall_x(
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
);
def wall_y(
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
);
def chamber(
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
) -> Space;
def step_way(build: Raising, prefab: Prefab, port: Port, depth: int = 3);
def step_ways(build: Raising, prefab: Prefab, floor: int = 1, depth: int = 3);
