def deck(build: Raising, x0: int, y0: int, x1: int, y1: int, z: int);
def stash(
    build: Raising,
    cx: int,
    cy: int,
    z: int,
    face: int,
    reward: str,
    game: str = "q1",
    breaks: bool = False,
) -> Cue;
def switchback(
    build: Raising,
    space: Space,
    x: int,
    y: int,
    z: int,
    direction: int,
    steps: int,
    width: int,
    side: int,
) -> list[int];
def bars(build: Raising, lever: Cue, ports: list[Port], long: int, wide: int);
