import math;
def keep_box(build: Raising, space: Space, x0: int, y0: int, x1: int, y1: int, z: int);
def deck(build: Raising, x0: int, y0: int, x1: int, y1: int, z: int);
def hurt(
    build: Raising,
    x0: float,
    y0: float,
    z0: float,
    x1: float,
    y1: float,
    z1: float,
    damage: int = 5,
);
def key_taken(build: Raising, key: str, x: float, y: float, z: int) -> Cue;
def pit_fall(build: Raising, x0: int, y0: int, x1: int, y1: int, z: int, message: str, wakes: Cue);
def pad_to(build: Raising, x: float, y: float, z: int, lx: float, ly: float, lz: int);
def closets(build: Raising, opens: Cue, side: int, floor: int, xs: list[int], foes: list[str]);
def wake_on(
    build: Raising,
    x0: float,
    y0: float,
    x1: float,
    y1: float,
    z: float,
    after: float = 0.5,
    high: float = 6.0,
) -> Cue;
def sliding_pair(build: Raising, space: Space, x: int, y0: int, y1: int, z: int, high: int);
