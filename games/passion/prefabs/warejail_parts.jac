def shutter(build: Raising, prefab: Prefab, port: Port) -> Cue;
def inside_port(prefab: Prefab, port: Port) -> list[float];
def outside_port(prefab: Prefab, port: Port) -> list[float];
def auto_shutters(build: Raising, dice: Stream, prefab: Prefab, ports: list[Port], chance: float);
def key_cue(build: Raising, key: str, x: float, y: float, z: int) -> Cue;
def belt_crates(
    build: Raising,
    dice: Stream,
    x0: int,
    x1: int,
    y: int,
    z: int,
    count: int,
    along_x: bool = True,
    high: int = 2,
) -> list[Cue];
def sparking(build: Raising, x: float, y: float, z: float, direction: int, every: float);
def guards(
    build: Raising, cue: Cue, spots: list[list[float]], z: int, kinds: list[str], angle: float
) -> Cue;
def charges(build: Raising, cue: Cue, spots: list[list[float]], gap: float);
def stash(
    build: Raising, x0: int, y0: int, x1: int, y1: int, z: int, face: int, item: str, game: str
);
def keep_row(build: Raising, space: Space, x: int, y: int, z: int, direction: int, width: int);
def port_near(ports: list[Port], face: int, floor: int, along: float, reach: float) -> bool;
def called_lift(build: Raising, x0: int, y0: int, x1: int, y1: int, bottom: int, top: int) -> Cue;
def closets(
    build: Raising,
    cue: Cue,
    xs: list[int],
    line: int,
    out: int,
    z: int,
    kinds: list[str],
    angle: float,
);
def gate_pair(
    build: Raising,
    dice: Stream,
    enter: Port,
    long: int,
    wide: int,
    wall: int,
    low: int,
    tall: int,
    key: str,
    panels: int = 2,
) -> Space;
def post_button(build: Raising, x: int, y: int, z: int, direction: int, shot: bool = False) -> Cue;
def crane(build: Raising, x: int, a: int, b: int, z: int, along_x: bool = False) -> Cue;
def laser(
    build: Raising, x: float, y: float, z: float, direction: int, on: bool = True, damage: int = 4
) -> Cue;
def laser_grid(
    build: Raising, xs: list[float], y: float, z: int, heights: list[float], back: bool = False
) -> list[Cue];
def bars(build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float) -> Cue;
def drip(build: Raising, x: float, y: float, z: float, every: float);
def hurt(
    build: Raising,
    x0: float,
    y0: float,
    z0: float,
    x1: float,
    y1: float,
    z1: float,
    damage: int,
    on: bool = True,
) -> Cue;
def merlons(build: Raising, line: int, start: int, finish: int, z: int);
def sweeper(
    build: Raising,
    x0: float,
    y0: float,
    x1: float,
    y1: float,
    z: float,
    lx: float,
    ly: float,
    lz: float,
    speed: float,
) -> Cue;
def pulse_wave(build: Raising, beams: list[Cue], period: float, step: float);
