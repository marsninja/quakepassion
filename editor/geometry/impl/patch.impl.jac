impl points_text(points: list[Vec3]) -> str {
    words: list[str] = [];
    for point in points {
        for value in [point.x, point.y, point.z] {
            nearest = float(round(value));
            words.append(
                str(int(nearest)) if abs(value - nearest) < 0.005 else str(round(value, 2))
            );
        }
    }
    return " ".join(words);
}

impl points_from(text: str, count: int) -> list[Vec3] | None {
    numbers: list[float] = [];
    for word in text.split() {
        try {
            numbers.append(float(word));
        } except ValueError {
            return None;
        }
    }
    if count < 1 or len(numbers) != count * 3 {
        return None;
    }
    return [
        Vec3(x=numbers[i * 3], y=numbers[i * 3 + 1], z=numbers[i * 3 + 2])
        for i in range(count)
    ];
}

impl curve_at(a: Vec3, b: Vec3, c: Vec3, t: float) -> Vec3 {
    back = 1.0 - t;
    return a.scale(back * back).add(b.scale(2.0 * t * back)).add(c.scale(t * t));
}

impl patch_surface(
    points: list[Vec3], width: int, height: int, steps: int = 4
) -> tuple[int, int, list[Vec3]] {
    if width < 3
        or height < 3
        or width % 2 == 0
        or height % 2 == 0
        or len(points) != width * height
        or steps < 1
    {
        return (0, 0, []);
    }
    columns = (width - 1) // 2 * steps + 1;
    rows = (height - 1) // 2 * steps + 1;
    found: list[Vec3] = [];
    for row in range(rows) {
        block_row = min(row // steps, (height - 1) // 2 - 1);
        v = float(row - block_row * steps) / float(steps);
        for column in range(columns) {
            block_column = min(column // steps, (width - 1) // 2 - 1);
            u = float(column - block_column * steps) / float(steps);
            across: list[Vec3] = [];
            for k in range(3) {
                base = (block_row * 2 + k) * width + block_column * 2;
                across.append(curve_at(points[base], points[base + 1], points[base + 2], u));
            }
            found.append(curve_at(across[0], across[1], across[2], v));
        }
    }
    return (columns, rows, found);
}

impl patch_brushes(
    points: list[Vec3],
    width: int,
    height: int,
    steps: int = 4,
    thickness: float = 8.0,
    material: str = "",
    like: list[Side] = [],
    places: list[float] = [],
) -> list[list[Side]] {
    grid = patch_surface(points, width, height, steps);
    skin: list[Vec3] = [];
    if len(places) == width * height * 2 {
        skin = patch_surface(
            [Vec3(x=places[index * 2], y=places[index * 2 + 1]) for index in range(width * height)],
            width,
            height,
            steps,
        )[2];
    }
    columns = grid[0];
    rows = grid[1];
    surface = grid[2];
    made: list[list[Side]] = [];
    if columns < 2 or rows < 2 {
        return made;
    }
    normals: list[Vec3] = [Vec3() for point in surface];
    for row in range(rows - 1) {
        for column in range(columns - 1) {
            a = row * columns + column;
            b = a + 1;
            c = a + columns + 1;
            d = a + columns;
            for trio in [[a, b, c], [a, c, d]] {
                out = surface[trio[1]].sub(surface[trio[0]]).cross(
                    surface[trio[2]].sub(surface[trio[0]])
                );
                for index in trio {
                    normals[index] = normals[index].add(out);
                }
            }
        }
    }
    backs: list[Vec3] = [];
    for (index, point) in enumerate(surface) {
        out = normals[index];
        if out.length() < 0.000001 {
            backs.append(point);
        } else {
            backs.append(point.sub(out.normalized().scale(thickness)));
        }
    }
    for row in range(rows - 1) {
        for column in range(columns - 1) {
            a = row * columns + column;
            b = a + 1;
            c = a + columns + 1;
            d = a + columns;
            for trio in [[a, b, c], [a, c, d]] {
                area = surface[trio[1]].sub(surface[trio[0]]).cross(
                    surface[trio[2]].sub(surface[trio[0]])
                ).length();
                if area < 0.5 {
                    continue;
                }
                corners: list[Vec3] = [];
                for index in trio {
                    corners.append(surface[index]);
                    corners.append(backs[index]);
                }
                prism = hull_sides(corners, like, material);
                if len(prism) >= 4 and len(skin) == len(surface) {
                    out = surface[trio[1]].sub(surface[trio[0]]).cross(
                        surface[trio[2]].sub(surface[trio[0]])
                    ).normalized();
                    laid = mapping_through(
                        [surface[trio[0]], surface[trio[1]], surface[trio[2]]],
                        [
                            skin[trio[0]].x,
                            skin[trio[0]].y,
                            skin[trio[1]].x,
                            skin[trio[1]].y,
                            skin[trio[2]].x,
                            skin[trio[2]].y,
                        ],
                    );
                    if laid is not None {
                        for (number, side) in enumerate(prism) {
                            if abs(side.plane.normal.dot(out)) > 0.999
                                and abs(side.plane.side(surface[trio[0]])) < 0.1
                            {
                                prism[number] = side_like(side, None, laid);
                            }
                        }
                    }
                }
                if len(prism) >= 4 {
                    made.append(prism);
                }
            }
        }
    }
    return made;
}

impl patch_points(kind: str, low: Vec3, high: Vec3) -> tuple[int, int, list[Vec3]] {
    middle = low.add(high).scale(0.5);
    points: list[Vec3] = [];
    if kind == "endcap" {
        for z in [low.z, middle.z, high.z] {
            for (x, y) in [
                (low.x, low.y),
                (low.x, high.y),
                (middle.x, high.y),
                (high.x, high.y),
                (high.x, low.y),
            ] {
                points.append(Vec3(x=x, y=y, z=z));
            }
        }
        return (5, 3, points);
    }
    if kind == "sheet" {
        for y in [low.y, middle.y, high.y] {
            for x in [low.x, middle.x, high.x] {
                points.append(Vec3(x=x, y=y, z=high.z));
            }
        }
        return (3, 3, points);
    }
    if kind == "arch" {
        for y in [high.y, middle.y, low.y] {
            for (x, z) in [
                (low.x, low.z),
                (low.x, high.z),
                (middle.x, high.z),
                (high.x, high.z),
                (high.x, low.z),
            ] {
                points.append(Vec3(x=x, y=y, z=z));
            }
        }
        return (5, 3, points);
    }
    if kind == "bevel" {
        for z in [low.z, middle.z, high.z] {
            for (x, y) in [(low.x, high.y), (low.x, low.y), (high.x, low.y)] {
                points.append(Vec3(x=x, y=y, z=z));
            }
        }
        return (3, 3, points);
    }
    if kind == "cylinder" or kind == "cone" {
        ring = [
            (middle.x, low.y),
            (high.x, low.y),
            (high.x, middle.y),
            (high.x, high.y),
            (middle.x, high.y),
            (low.x, high.y),
            (low.x, middle.y),
            (low.x, low.y),
            (middle.x, low.y),
        ];
        for (level, pinch) in [
            (low.z, 1.0),
            (middle.z, 0.5 if kind == "cone" else 1.0),
            (high.z, 0.0 if kind == "cone" else 1.0),
        ] {
            for (x, y) in ring {
                points.append(
                    Vec3(
                        x=middle.x + (x - middle.x) * pinch,
                        y=middle.y + (y - middle.y) * pinch,
                        z=level,
                    ),
                );
            }
        }
        return (9, 3, points);
    }
    return (0, 0, points);
}

impl points_shifted(text: str, delta: Vec3) -> str {
    words = text.split();
    points = points_from(text, len(words) // 3);
    if points is None {
        return text;
    }
    return points_text([point.add(delta) for point in points]);
}

impl points_carried(text: str, pivot: Vec3, across: Vec3, along: Vec3, upward: Vec3) -> str {
    words = text.split();
    points = points_from(text, len(words) // 3);
    if points is None {
        return text;
    }
    moved: list[Vec3] = [];
    for point in points {
        away = point.sub(pivot);
        moved.append(
            pivot.add(across.scale(away.x)).add(along.scale(away.y)).add(upward.scale(away.z))
        );
    }
    return points_text(moved);
}

impl points_reversed(text: str, width: int) -> str {
    words = text.split();
    points = points_from(text, len(words) // 3);
    if points is None or width < 2 or len(points) % width != 0 {
        return text;
    }
    turned: list[Vec3] = [];
    for row in range(len(points) // width) {
        for column in range(width) {
            turned.append(points[row * width + width - 1 - column]);
        }
    }
    return points_text(turned);
}

impl grid_grown(
    points: list[Vec3], width: int, height: int, way: str
) -> tuple[int, int, list[Vec3]] {
    if width < 3 or height < 3 or len(points) != width * height {
        return (width, height, points);
    }
    grown: list[Vec3] = [];
    if way == "u" {
        for row in range(height) {
            last = points[row * width + width - 1];
            step = last.sub(points[row * width + width - 2]);
            for column in range(width) {
                grown.append(points[row * width + column]);
            }
            grown.append(last.add(step));
            grown.append(last.add(step.scale(2.0)));
        }
        return (width + 2, height, grown);
    }
    for point in points {
        grown.append(point);
    }
    for more in [1.0, 2.0] {
        for column in range(width) {
            last = points[(height - 1) * width + column];
            grown.append(last.add(last.sub(points[(height - 2) * width + column]).scale(more)));
        }
    }
    return (width, height + 2, grown);
}

impl grid_shrunk(
    points: list[Vec3], width: int, height: int, way: str
) -> tuple[int, int, list[Vec3]] {
    if len(points) != width * height or (way == "u" and width < 5) or (way != "u" and height < 5) {
        return (width, height, points);
    }
    kept: list[Vec3] = [];
    if way == "u" {
        for row in range(height) {
            for column in range(width - 2) {
                kept.append(points[row * width + column]);
            }
        }
        return (width - 2, height, kept);
    }
    for index in range(width * (height - 2)) {
        kept.append(points[index]);
    }
    return (width, height - 2, kept);
}

impl places_text(places: list[float]) -> str {
    return " ".join([
        str(int(each)) if each == float(int(each)) else str(round(each, 3))
        for each in places
    ]);
}

impl places_from(text: str, count: int) -> list[float] {
    found: list[float] = [];
    for word in text.split() {
        try {
            found.append(float(word));
        } except ValueError {
            return [];
        }
    }
    return found if len(found) == count * 2 else [];
}

impl places_even(width: int, height: int, wide: float, tall: float) -> list[float] {
    found: list[float] = [];
    for row in range(height) {
        for column in range(width) {
            found.append(wide * float(column) / float(max(1, width - 1)));
            found.append(tall * float(row) / float(max(1, height - 1)));
        }
    }
    return found;
}

impl places_projected_from(points: list[Vec3], mapping: Mapping) -> list[float] {
    found: list[float] = [];
    for point in points {
        spot = mapping_place(mapping, point);
        found.append(spot[0]);
        found.append(spot[1]);
    }
    return found;
}

impl places_slid(
    places: list[float], width: int, height: int, way: str, which: int, across: float, down: float
) -> list[float] {
    made = list(places);
    for row in range(height) {
        for column in range(width) {
            chosen = way == "all"
                or (way == "row" and row == which)
                or (way == "col" and column == which);
            if chosen and (row * width + column) * 2 + 1 < len(made) {
                made[(row * width + column) * 2] += across;
                made[(row * width + column) * 2 + 1] += down;
            }
        }
    }
    return made;
}
