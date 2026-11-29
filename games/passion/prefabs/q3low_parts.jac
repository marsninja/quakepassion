import math;
def slab(build: Raising, x0: int, y0: int, x1: int, y1: int, z: int, thick: int = 1);
def keep_box(build: Raising, space: Space, x0: int, y0: int, x1: int, y1: int, z: int);
def hurt(
    build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, damage: int
);
def lava(
    build: Raising,
    x0: int,
    y0: int,
    z0: int,
    x1: int,
    y1: int,
    z1: int,
    damage: int = 20,
    steps: bool = True,
) -> Space;
def hint(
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
) -> Cue;
def wake_later(build: Raising, cue: Cue, seconds: float) -> Cue;
def pad(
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
);
def flying_stair(
    build: Raising, x: int, y: int, z: int, direction: int, steps: int, width: int, thick: int = 2
);
def sliding_pair(
    build: Raising, x: int, y0: int, y1: int, z0: int, z1: int, fired: bool = False
) -> Cue;
def columns(build: Raising, spots: list[list[int]], z0: int, z1: int);
def slab_except(build: Raising, x0: int, y0: int, x1: int, y1: int, z: int, hole: list[int]);
def keep_frame(build: Raising, space: Space, x0: int, y0: int, x1: int, y1: int, z: int);
def lava_stones(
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
) -> list[int];
def pad_to(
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
);
