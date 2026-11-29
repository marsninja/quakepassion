def slab(build: Raising, x0: int, y0: int, x1: int, y1: int, z: int);
def keep_box(build: Raising, space: Space, x0: int, y0: int, x1: int, y1: int, z: int);
def arcade(
    build: Raising, line: int, start: int, finish: int, z0: int, z1: int, every: int, along_y: bool
);
def stash(build: Raising, line: int, along: int, z: int, direction: int, reward: str) -> Cue;
def closets(
    build: Raising, cue: Cue, line: int, starts: list[int], z: int, direction: int, kinds: list[str]
);
def spike_wall(
    build: Raising,
    cue: Cue,
    line: int,
    start: int,
    finish: int,
    high: float,
    every: int,
    along_y: bool,
    direction: int,
);
def key_cue(build: Raising, key: str, x: float, y: float, z: int) -> Cue;
def plain_door(build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float);
def ramp(build: Raising, x: int, y: int, z: int, direction: int, steps: int, width: int);
def flood(build: Raising, x0: int, y0: int, z0: int, x1: int, y1: int, z1: int);
def keep_ring(build: Raising, space: Space, x0: int, y0: int, x1: int, y1: int, z: int);
def low_rocks(
    build: Raising,
    dice: Stream,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    z: int,
    count: int,
    high: int,
    clear: list[list[int]],
);
def sump(build: Raising, x: int, y: int, bottom: int, top: int, wide: int);
