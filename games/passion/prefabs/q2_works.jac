import math;
def deck(build: Raising, x0: int, y0: int, x1: int, y1: int, z: int);
def keep_box(build: Raising, space: Space, x0: int, y0: int, x1: int, y1: int, z: int);
def sparking(build: Raising, x: float, y: float, z: float, direction: int, seconds: float);
def blast_chain(build: Raising, cue: Cue, points: list[list[float]], step: float) -> Cue;
def stash(
    build: Raising, x0: int, y0: int, z: int, direction: int, item: str, high: int = 7
) -> Cue;
def squad(build: Raising, cue: Cue, spots: list[list[float]], kinds: list[str], angle: float);
def held_door(
    build: Raising,
    prefab: Prefab,
    port: Port,
    cue: Cue,
    hint: str = "This door is opened elsewhere",
);
def rounds(build: Raising, kind: str, points: list[list[float]], z: int);
def beamed(
    build: Raising,
    cue: Cue,
    x0: int,
    y0: int,
    z0: int,
    kind: str,
    tx: float,
    ty: float,
    tz: int,
    angle: float,
);
def hidden_closet(
    build: Raising, x0: int, y0: int, z: int, direction: int, item: str, high: int = 7
) -> Cue;
def shatter_row(
    build: Raising,
    cue: Cue,
    panes: list[list[float]],
    inside: list[list[float]],
    kinds: list[str],
    angle: float,
    step: float,
    deaths: Cue | None = None,
) -> Cue;
def laser_burst(
    build: Raising, cue: Cue, x: float, y: float, z: float, direction: int, seconds: float
);
def key_taken(build: Raising, key: str, x: float, y: float, z: int) -> Cue;
def closets(build: Raising, cue: Cue, side: int, floor: int, xs: list[int], foes: list[str]);
def splashing(build: Raising, x: float, y: float, z: float, seconds: float);
def barrels(
    build: Raising,
    dice: Stream,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    z: int,
    count: int,
    clear: list[list[int]],
);
def pad_to(build: Raising, x: float, y: float, z: int, lx: float, ly: float, lz: int);
def hurting(
    build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, damage: int
);
