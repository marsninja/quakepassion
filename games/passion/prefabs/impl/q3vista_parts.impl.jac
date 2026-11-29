impl vista(face: int, along: float, floor: int) -> Port {
    return Port(face=face, along=along, floor=floor, wide=8, high=16);
}

impl rising_bays(build: Raising, one: int, two: int, y0: int, x1: int, y1: int) {
    build.solid(one, y0, 0, x1, y1, 1);
    build.solid(one + 1, y0, 1, x1, y1, 2);
    build.solid(two, y0, 2, x1, y1, 3);
    build.solid(two + 1, y0, 3, x1, y1, 4);
}

impl bay_floor(x: int, one: int, two: int) -> int {
    if x < one {
        return 0;
    }
    if x == one {
        return 1;
    }
    if x < two {
        return 2;
    }
    if x == two {
        return 3;
    }
    return 4;
}

impl daylight(
    build: Raising,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    floors: list[int],
    every: int = 7,
    strength: int = 300,
) {
    for z in floors {
        for y in range(y0 + 2, y1 - 1, every) {
            for x in range(x0 + 2, x1 - 1, every) {
                at = build.units(float(x) + 0.5, float(y) + 0.5, float(z));
                build.casting.put({
                    "classname": "light",
                    "origin": origin_text(at.x, at.y, at.z + 128.0),
                    "light": str(strength),
                    "_color": "255 250 235",
                });
            }
        }
    }
}
