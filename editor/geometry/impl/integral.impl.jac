impl near_whole(value: float) -> float {
    nearest = float(round(value));
    return nearest if abs(value - nearest) < 0.0000001 else value;
}

impl on_grid(point: Vec3, grid: float) -> Vec3 {
    return Vec3(
        x=float(round(point.x / grid)) * grid,
        y=float(round(point.y / grid)) * grid,
        z=float(round(point.z / grid)) * grid,
    );
}

impl plane_of(points: list[Vec3], facing: Vec3) -> Plane3 | None {
    if len(points) < 3 {
        return None;
    }
    first = points[0];
    second = first;
    for point in points {
        if point.sub(first).length() > second.sub(first).length() {
            second = point;
        }
    }
    third = first;
    widest = 0.0;
    for point in points {
        spread = second.sub(first).cross(point.sub(first)).length();
        if spread > widest {
            widest = spread;
            third = point;
        }
    }
    if widest < 0.0001 {
        return None;
    }
    found = plane_through(first, second, third);
    if found is None {
        return None;
    }
    return found if found.normal.dot(facing) > 0.0 else found.flipped();
}

impl faces_astray(sides: list[Side], chosen: list[int], grid: float = 1.0) -> float {
    step = grid if grid > 0.0 else 1.0;
    outlines = brush_windings(sides);
    worst = 0.0;
    for index in chosen {
        if index < 0 or index >= len(outlines) {
            continue;
        }
        for corner in outlines[index] {
            worst = max(worst, on_grid(corner, step).sub(corner).length());
        }
    }
    return worst;
}

impl sides_integral(sides: list[Side], chosen: list[int], grid: float = 1.0) -> list[Side] {
    step = grid if grid > 0.0 else 1.0;
    outlines = brush_windings(sides);
    made = list(sides);
    for index in chosen {
        if index < 0 or index >= len(sides) or len(outlines[index]) < 3 {
            continue;
        }
        laid = plane_of(
            [on_grid(corner, step) for corner in outlines[index]], sides[index].plane.normal
        );
        if laid is None {
            continue;
        }
        whole = Plane3(
            normal=Vec3(
                x=near_whole(laid.normal.x),
                y=near_whole(laid.normal.y),
                z=near_whole(laid.normal.z),
            ),
            dist=near_whole(laid.dist),
        );
        was = sides[index].plane;
        if whole.normal.sub(was.normal).length() < 0.000000001
            and abs(whole.dist - was.dist) < 0.000000001
        {
            continue;
        }
        made[index] = side_on(sides[index], whole);
    }
    return made;
}

impl normal_snapped(normal: Vec3, step: float = 15.0) -> Vec3 {
    long = normal.length();
    if long < 0.000001 or step <= 0.0 {
        return normal;
    }
    unit = normal.scale(1.0 / long);
    tilt = math.degrees(math.asin(max(-1.0, min(1.0, unit.z))));
    heading = math.degrees(math.atan2(unit.y, unit.x));
    tilt = float(round(tilt / step)) * step;
    heading = float(round(heading / step)) * step;
    level = math.cos(math.radians(tilt));
    return Vec3(
        x=near_whole(level * math.cos(math.radians(heading)) * 1000000.0) / 1000000.0,
        y=near_whole(level * math.sin(math.radians(heading)) * 1000000.0) / 1000000.0,
        z=near_whole(math.sin(math.radians(tilt)) * 1000000.0) / 1000000.0,
    );
}

impl sides_angled(sides: list[Side], chosen: list[int], step: float = 15.0) -> list[Side] {
    outlines = brush_windings(sides);
    made = list(sides);
    for index in chosen {
        if index < 0 or index >= len(sides) or len(outlines[index]) < 3 {
            continue;
        }
        middle = Vec3();
        for corner in outlines[index] {
            middle = middle.add(corner);
        }
        middle = middle.scale(1.0 / float(len(outlines[index])));
        facing = normal_snapped(sides[index].plane.normal, step).normalized();
        if facing.sub(sides[index].plane.normal).length() < 0.0000001 {
            continue;
        }
        made[index] = side_on(sides[index], Plane3(normal=facing, dist=facing.dot(middle)));
    }
    return made;
}
