def open_ways(build: Raising, space: Space, prefab: Prefab);
def taken_way(prefab: Prefab, index: int) -> bool;
def charges(build: Raising, cue: Cue, points: list[list[float]], gap: float = 0.3);
def sparking(build: Raising, seconds: float, x: float, y: float, z: float, direction: int);
def shelling(build: Raising, seconds: float, points: list[list[float]]);
def hurting(
    build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, damage: int
);
def stash(build: Raising, line: int, at: int, z: int, along_y: bool, out: int, item: str);
def crate_pile(build: Raising, x: int, y: int, z: int, direction: int, count: int);
def port_door(build: Raising, prefab: Prefab, port: Port, cue: Cue);
def squad(build: Raising, cue: Cue, spots: list[list[float]], kinds: list[str], angle: float);
def keep_box(build: Raising, space: Space, x0: int, y0: int, x1: int, y1: int, z: int);
def plat(build: Raising, space: Space, x0: int, y0: int, x1: int, y1: int, bottom: int, top: int);
def laser(
    build: Raising, x: float, y: float, z: float, tx: float, ty: float, tz: float, on: bool = True
) -> Cue;
def quake(build: Raising, x: float, y: float, z: float, seconds: int) -> Cue;
def key_doors(build: Raising, x0: float, y0: float, y1: float, key: str);
