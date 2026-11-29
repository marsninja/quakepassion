def slab(build: Raising, x0: int, y0: int, x1: int, y1: int, z: int, thick: int = 1);
def hurt(
    build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, damage: int
) -> Cue;
def burning(
    build: Raising,
    x0: int,
    y0: int,
    z0: int,
    x1: int,
    y1: int,
    z1: int,
    code: int,
    damage: int = 20,
) -> Space;
def sparking(build: Raising, x: float, y: float, z: float, direction: int, seconds: float) -> Cue;
def stash(
    build: Raising,
    x: int,
    y: int,
    z: int,
    face: int,
    item: str,
    game: str = "q2",
    hidden: bool = True,
) -> Cue;
def charges(build: Raising, cue: Cue, points: list[list[float]], step: float);
def press(
    build: Raising,
    x: float,
    y: float,
    size: list[float],
    low: float,
    high: float,
    speed: float,
    pause: float,
) -> Cue;
def cart(build: Raising, stops: list[list[float]], speed: float, pause: float) -> Cue;
def timer_off(build: Raising, seconds: float) -> Cue;
def port_door(build: Raising, long: int, wide: int, port: Port, cue: Cue);
def sealed(build: Raising, long: int, wide: int, port: Port, material: str);
def crusher(
    build: Raising,
    x: float,
    y: float,
    size: list[float],
    low: float,
    high: float,
    speed: float,
    pause: float,
    damage: int,
) -> Cue;
def quake(build: Raising, x: float, y: float, z: float, seconds: int) -> Cue;
