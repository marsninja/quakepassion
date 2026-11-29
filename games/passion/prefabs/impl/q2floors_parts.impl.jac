impl sunken(
    build: Raising, space: Space, x0: int, y0: int, x1: int, y1: int, z: int, drop: int = 1
) {
    build.widen(space, x0, y0, z - drop, x1, y1, z);
}

impl stepped_bed(build: Raising, x0: int, y0: int, x1: int, y1: int, z: int, every: int) {
    for x in range(x0 + every, x1, 2 * every) {
        build.solid(x, y0, z, min(x + every, x1), y1, z + 1);
    }
}
