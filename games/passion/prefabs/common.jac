def stair(build: Raising, x: int, y: int, z: int, direction: int, steps: int, width: int);
def apart(box: list[int], clear: list[list[int]]) -> bool;
def pillars(
    build: Raising,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    z0: int,
    z1: int,
    every: int,
    clear: list[list[int]],
);
def boulders(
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
def stalactites(
    build: Raising, dice: Stream, x0: int, y0: int, x1: int, y1: int, top: int, count: int
);
def niches(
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
) -> list[list[float]];
def key_item(key: str) -> str;
def key_ambush(
    build: Raising,
    key: str,
    x: float,
    y: float,
    z: int,
    side: int,
    floor: int,
    xs: list[int],
    foes: list[str],
);
def ring_path(x0: int, y0: int, x1: int, y1: int, width: int) -> list[list[int]];
def spiral(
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
) -> list[list[int]];
def ring_landing(
    x0: int, y0: int, x1: int, y1: int, width: int, steps: int, landing: int
) -> list[float];
def gate_into(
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
) -> Space;
def lift(build: Raising, x0: int, y0: int, x1: int, y1: int, bottom: int, top: int);
