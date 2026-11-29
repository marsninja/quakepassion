def vista(face: int, along: float, floor: int) -> Port;
def rising_bays(build: Raising, one: int, two: int, y0: int, x1: int, y1: int);
def bay_floor(x: int, one: int, two: int) -> int;
def daylight(
    build: Raising,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    floors: list[int],
    every: int = 7,
    strength: int = 300,
);
