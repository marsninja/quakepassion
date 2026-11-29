import math;
def deck(build: Raising, x0: int, y0: int, x1: int, y1: int, z: int, thick: int = 2);
def keep_box(build: Raising, space: Space, x0: int, y0: int, x1: int, y1: int, z: int);
def hurt(
    build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, damage: int
);
def void_floor(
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
);
def throw(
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
);
def void_pads(
    build: Raising,
    space: Space,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    z: int,
    pads: list[list[float]],
    keeps: list[list[int]],
);
def wake_later(build: Raising, touched: Cue, seconds: float) -> Cue;
def flying_stair(
    build: Raising, x: int, y: int, z: int, direction: int, steps: int, width: int, thick: int = 2
);
def columns(build: Raising, spots: list[list[int]], z0: int, z1: int);
def hint(
    build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, message: str
) -> Cue;
def floor_slab(
    build: Raising,
    space: Space,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    z: int,
    holes: list[list[int]],
    thick: int = 2,
);
def slide_door(
    build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, direction: int
);
