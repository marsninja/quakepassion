impl deck(build: Raising, x0: int, y0: int, x1: int, y1: int, z: int) {
    build.solid(x0, y0, z - 1, x1, y1, z);
}

impl stash(
    build: Raising,
    cx: int,
    cy: int,
    z: int,
    face: int,
    reward: str,
    game: str = "q1",
    breaks: bool = False,
) -> Cue {
    build.solid(cx, cy, z, cx + 4, cy + 4, z + 6);
    if face == 1 {
        closet = [cx + 1, cy, cx + 3, cy + 2];
        door = [cx + 1, cy + 2, cx + 3, cy + 4];
        slide = 3;
    } elif face == 3 {
        closet = [cx + 1, cy + 2, cx + 3, cy + 4];
        door = [cx + 1, cy, cx + 3, cy + 2];
        slide = 1;
    } elif face == 0 {
        closet = [cx, cy + 1, cx + 2, cy + 3];
        door = [cx + 2, cy + 1, cx + 4, cy + 3];
        slide = 2;
    } else {
        closet = [cx + 2, cy + 1, cx + 4, cy + 3];
        door = [cx, cy + 1, cx + 2, cy + 3];
        slide = 0;
    }
    build.room(closet[0], closet[1], z, closet[2], closet[3], z + 4);
    if breaks {
        build.breakable(
            float(door[0]),
            float(door[1]),
            float(z),
            float(door[2]),
            float(door[3]),
            float(z + 4),
            20,
        );
    } else {
        build.secret_door(
            float(door[0]),
            float(door[1]),
            float(z),
            float(door[2]),
            float(door[3]),
            float(z + 4),
            slide,
        );
    }
    found = build.secret(
        float(closet[0]),
        float(closet[1]),
        float(z),
        float(closet[2]),
        float(closet[3]),
        float(z + 3),
    );
    build.supply(float(closet[0]) + 1.0, float(closet[1]) + 1.0, z, reward, game);
    return found;
}

impl switchback(
    build: Raising,
    space: Space,
    x: int,
    y: int,
    z: int,
    direction: int,
    steps: int,
    width: int,
    side: int,
) -> list[int] {
    half = steps // 2;
    rest = steps - half;
    step_x = 1 if direction == 0 else -1;
    other_y = y + width if side > 0 else y - width;
    for step in range(half) {
        at = x + step * step_x;
        build.solid(at, y, z, at + 1, y + width, z + step + 1);
    }
    turn_x = x + half * step_x;
    low_y = min(y, other_y);
    build.solid(turn_x, low_y, z, turn_x + 1, low_y + 2 * width, z + half);
    for step in range(rest) {
        at = turn_x - (step + 1) * step_x;
        build.solid(at, other_y, z + half + step, at + 1, other_y + width, z + half + step + 1);
    }
    top_x = turn_x - rest * step_x;
    for across in range(width) {
        build.keep(space, top_x, other_y + across, z + steps);
        build.keep(space, turn_x, low_y + across, z + half);
        build.keep(space, turn_x, low_y + width + across, z + half);
    }
    return [top_x - step_x, other_y, z + steps];
}

impl bars(build: Raising, lever: Cue, ports: list[Port], long: int, wide: int) {
    for port in ports {
        low = port.along - float(port.wide) * 0.5;
        high = port.along + float(port.wide) * 0.5;
        floor = float(port.floor);
        top = float(port.floor + port.high);
        if port.face == 0 {
            lever +>:Fires:+> build.opened(float(long - 1), low, floor, float(long), high, top);
        } elif port.face == 1 {
            lever +>:Fires:+> build.opened(low, float(wide - 1), floor, high, float(wide), top);
        } elif port.face == 3 {
            lever +>:Fires:+> build.opened(low, 0.0, floor, high, 1.0, top);
        }
    }
}
