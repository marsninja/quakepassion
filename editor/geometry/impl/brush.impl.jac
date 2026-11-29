impl Plane3.side(point: Vec3) -> float {
    return self.normal.dot(point) - self.dist;
}

impl Plane3.moved(delta: Vec3) -> Plane3 {
    return Plane3(normal=self.normal, dist=self.dist + self.normal.dot(delta));
}

impl Plane3.flipped -> Plane3 {
    return Plane3(normal=self.normal.scale(-1.0), dist=-self.dist);
}

impl plane_through(a: Vec3, b: Vec3, c: Vec3) -> Plane3 | None {
    normal = c.sub(a).cross(b.sub(a));
    if normal.length() < 0.000001 {
        return None;
    }
    normal = normal.normalized();
    return Plane3(normal=normal, dist=normal.dot(a));
}

impl Mapping.texel(point: Vec3) -> list[float] {
    return [
        point.dot(self.s_axis) / (self.s_scale if self.s_scale != 0.0 else 1.0) + self.s_shift,
        point.dot(self.t_axis) / (self.t_scale if self.t_scale != 0.0 else 1.0) + self.t_shift,
    ];
}

impl classic_axes(normal: Vec3) -> list[Vec3] {
    bases = [
        [Vec3(z=1.0), Vec3(x=1.0), Vec3(y=-1.0)],
        [Vec3(z=-1.0), Vec3(x=1.0), Vec3(y=-1.0)],
        [Vec3(x=1.0), Vec3(y=1.0), Vec3(z=-1.0)],
        [Vec3(x=-1.0), Vec3(y=1.0), Vec3(z=-1.0)],
        [Vec3(y=1.0), Vec3(x=1.0), Vec3(z=-1.0)],
        [Vec3(y=-1.0), Vec3(x=1.0), Vec3(z=-1.0)],
    ];
    best = 0;
    reach = 0.0;
    for i in range(6) {
        along = normal.dot(bases[i][0]);
        if along > reach {
            reach = along;
            best = i;
        }
    }
    return [bases[best][1], bases[best][2]];
}

impl classic_mapping(
    normal: Vec3, s_shift: float, t_shift: float, rotation: float, s_scale: float, t_scale: float
) -> Mapping {
    axes = classic_axes(normal);
    s_axis = axes[0];
    t_axis = axes[1];
    if rotation != 0.0 {
        turn = math.radians(rotation);
        cosine = math.cos(turn);
        sine = math.sin(turn);
        first = 0 if abs(s_axis.x) > 0.5 else (1 if abs(s_axis.y) > 0.5 else 2);
        second = 0 if abs(t_axis.x) > 0.5 else (1 if abs(t_axis.y) > 0.5 else 2);
        s_parts = [s_axis.x, s_axis.y, s_axis.z];
        t_parts = [t_axis.x, t_axis.y, t_axis.z];
        for parts in [s_parts, t_parts] {
            one = cosine * parts[first] - sine * parts[second];
            two = sine * parts[first] + cosine * parts[second];
            parts[first] = one;
            parts[second] = two;
        }
        s_axis = Vec3(x=s_parts[0], y=s_parts[1], z=s_parts[2]);
        t_axis = Vec3(x=t_parts[0], y=t_parts[1], z=t_parts[2]);
    }
    return Mapping(
        s_axis=s_axis,
        t_axis=t_axis,
        s_shift=s_shift,
        t_shift=t_shift,
        s_scale=s_scale if s_scale != 0.0 else 1.0,
        t_scale=t_scale if t_scale != 0.0 else 1.0,
        rotation=rotation,
    );
}

impl plane_winding(plane: Plane3) -> list[Vec3] {
    normal = plane.normal;
    major = Vec3(z=1.0);
    if abs(normal.z) > abs(normal.x) and abs(normal.z) > abs(normal.y) {
        major = Vec3(x=1.0);
    }
    up = major.sub(normal.scale(major.dot(normal))).normalized();
    right = up.cross(normal);
    origin = normal.scale(plane.dist);
    up = up.scale(BRUSH_REACH);
    right = right.scale(BRUSH_REACH);
    return [
        origin.sub(right).add(up),
        origin.add(right).add(up),
        origin.add(right).sub(up),
        origin.sub(right).sub(up),
    ];
}

impl clip_winding(points: list[Vec3], plane: Plane3) -> list[Vec3] {
    count = len(points);
    if count == 0 {
        return [];
    }
    sides = [plane.side(point) for point in points];
    kept: list[Vec3] = [];
    for i in range(count) {
        corner = points[i];
        there = points[(i + 1) % count];
        near = sides[i];
        far = sides[(i + 1) % count];
        if near <= BRUSH_EPSILON {
            kept.append(corner);
        }
        if (near > BRUSH_EPSILON and far < -BRUSH_EPSILON)
            or (near < -BRUSH_EPSILON and far > BRUSH_EPSILON)
        {
            part = near / (near - far);
            kept.append(corner.add(there.sub(corner).scale(part)));
        }
    }
    return kept if len(kept) >= 3 else [];
}

impl brush_windings(sides: list[Side]) -> list[list[Vec3]] {
    result: list[list[Vec3]] = [];
    for i in range(len(sides)) {
        winding = plane_winding(sides[i].plane);
        for j in range(len(sides)) {
            if i != j and winding {
                winding = clip_winding(winding, sides[j].plane);
            }
        }
        result.append(tidy_winding(winding));
    }
    return result;
}

impl tidy_winding(points: list[Vec3]) -> list[Vec3] {
    kept: list[Vec3] = [];
    for point in points {
        if kept and point.sub(kept[-1]).length() < BRUSH_EPSILON {
            continue;
        }
        kept.append(point);
    }
    if len(kept) > 1 and kept[0].sub(kept[-1]).length() < BRUSH_EPSILON {
        kept.pop();
    }
    return kept if len(kept) >= 3 else [];
}

impl box_sides(low: Vec3, high: Vec3, material: str = "") -> list[Side] {
    faces = [
        (Vec3(x=1.0), high.x),
        (Vec3(x=-1.0), -low.x),
        (Vec3(y=1.0), high.y),
        (Vec3(y=-1.0), -low.y),
        (Vec3(z=1.0), high.z),
        (Vec3(z=-1.0), -low.z),
    ];
    sides: list[Side] = [];
    for (normal, dist) in faces {
        plane = Plane3(normal=normal, dist=dist);
        sides.append(
            Side(
                plane=plane,
                material=material,
                mapping=classic_mapping(normal, 0.0, 0.0, 0.0, 1.0, 1.0),
            ),
        );
    }
    return sides;
}

impl windings_bounds(windings: list[list[Vec3]]) -> list[Vec3] | None {
    low = Vec3(x=BRUSH_REACH, y=BRUSH_REACH, z=BRUSH_REACH);
    high = Vec3(x=-BRUSH_REACH, y=-BRUSH_REACH, z=-BRUSH_REACH);
    seen = False;
    for winding in windings {
        for point in winding {
            low = Vec3(x=min(low.x, point.x), y=min(low.y, point.y), z=min(low.z, point.z));
            high = Vec3(x=max(high.x, point.x), y=max(high.y, point.y), z=max(high.z, point.z));
            seen = True;
        }
    }
    return [low, high] if seen else None;
}

impl brush_holds(sides: list[Side], point: Vec3) -> bool {
    for side in sides {
        if side.plane.side(point) > BRUSH_EPSILON {
            return False;
        }
    }
    return True;
}

impl ray_enters_brush(sides: list[Side], start: Vec3, direction: Vec3) -> tuple[float, int] {
    enter = 0.0;
    leave = BRUSH_REACH * 4.0;
    entered = -1;
    for i in range(len(sides)) {
        plane = sides[i].plane;
        ahead = plane.side(start);
        turn = plane.normal.dot(direction);
        if abs(turn) < 0.0000001 {
            if ahead > 0.0 {
                return (-1.0, -1);
            }
            continue;
        }
        at = -ahead / turn;
        if turn < 0.0 {
            if at > enter {
                enter = at;
                entered = i;
            }
        } else {
            leave = min(leave, at);
        }
        if enter > leave {
            return (-1.0, -1);
        }
    }
    if entered < 0 {
        return (-1.0, -1);
    }
    return (enter, entered);
}

impl winding_area(points: list[Vec3]) -> float {
    total = Vec3();
    for i in range(1, len(points) - 1) {
        total = total.add(points[i].sub(points[0]).cross(points[i + 1].sub(points[0])));
    }
    return total.length() * 0.5;
}

impl brush_volume(sides: list[Side]) -> float {
    windings = brush_windings(sides);
    bounds = windings_bounds(windings);
    if bounds is None {
        return 0.0;
    }
    inside = bounds[0].add(bounds[1]).scale(0.5);
    total = 0.0;
    for i in range(len(sides)) {
        if windings[i] {
            total += winding_area(windings[i]) * abs(sides[i].plane.side(inside)) / 3.0;
        }
    }
    return total;
}

impl side_on(side: Side, plane: Plane3) -> Side {
    return Side(
        plane=plane,
        material=side.material,
        mapping=side.mapping,
        contents=side.contents,
        flags=side.flags,
        value=side.value,
    );
}

impl clip_sides(
    sides: list[Side], plane: Plane3, material: str = ""
) -> tuple[list[Side], list[Side]] {
    if not sides {
        return ([], []);
    }
    skin = material or sides[0].material;
    behind = False;
    ahead = False;
    for outline in brush_windings(sides) {
        for point in outline {
            reach = plane.side(point);
            if reach < -BRUSH_EPSILON {
                behind = True;
            } elif reach > BRUSH_EPSILON {
                ahead = True;
            }
        }
    }
    back: list[Side] = [];
    front: list[Side] = [];
    if behind {
        back = list(sides);
        if ahead {
            back.append(
                Side(
                    plane=plane,
                    material=skin,
                    mapping=classic_mapping(plane.normal, 0.0, 0.0, 0.0, 1.0, 1.0),
                ),
            );
        }
    }
    if ahead {
        front = list(sides);
        if behind {
            turned = plane.flipped();
            front.append(
                Side(
                    plane=turned,
                    material=skin,
                    mapping=classic_mapping(turned.normal, 0.0, 0.0, 0.0, 1.0, 1.0),
                ),
            );
        }
    }
    return (back, front);
}

impl turned_z(vector: Vec3, angle: float) -> Vec3 {
    cosine = math.cos(angle);
    sine = math.sin(angle);
    return Vec3(
        x=vector.x * cosine - vector.y * sine, y=vector.x * sine + vector.y * cosine, z=vector.z
    );
}

impl settled(value: float) -> float {
    nearest = float(round(value));
    return nearest if abs(value - nearest) < 0.0000001 else value;
}

impl settled_vector(vector: Vec3) -> Vec3 {
    return Vec3(x=settled(vector.x), y=settled(vector.y), z=settled(vector.z));
}

impl side_turned(side: Side, pivot: Vec3, angle: float) -> Side {
    normal = settled_vector(turned_z(side.plane.normal, angle));
    carried = pivot.add(turned_z(side.plane.normal.scale(side.plane.dist).sub(pivot), angle));
    mapping = side.mapping;
    s_axis = settled_vector(turned_z(mapping.s_axis, angle));
    t_axis = settled_vector(turned_z(mapping.t_axis, angle));
    return Side(
        plane=Plane3(normal=normal, dist=settled(normal.dot(carried))),
        material=side.material,
        mapping=Mapping(
            s_axis=s_axis,
            t_axis=t_axis,
            s_shift=mapping.s_shift
                - (pivot.dot(s_axis) - pivot.dot(mapping.s_axis)) / mapping.s_scale,
            t_shift=mapping.t_shift
                - (pivot.dot(t_axis) - pivot.dot(mapping.t_axis)) / mapping.t_scale,
            s_scale=mapping.s_scale,
            t_scale=mapping.t_scale,
            rotation=mapping.rotation,
        ),
        contents=side.contents,
        flags=side.flags,
        value=side.value,
    );
}

impl cylinder_sides(low: Vec3, high: Vec3, count: int = 12, material: str = "") -> list[Side] {
    count = max(3, min(64, count));
    middle = low.add(high).scale(0.5);
    across = (high.x - low.x) * 0.5;
    deep = (high.y - low.y) * 0.5;
    sides: list[Side] = [];
    for (normal, dist) in [(Vec3(z=1.0), high.z), (Vec3(z=-1.0), -low.z)] {
        sides.append(
            Side(
                plane=Plane3(normal=normal, dist=dist),
                material=material,
                mapping=classic_mapping(normal, 0.0, 0.0, 0.0, 1.0, 1.0),
            ),
        );
    }
    for i in range(count) {
        first = 2.0 * math.pi * float(i) / float(count);
        second = 2.0 * math.pi * float(i + 1) / float(count);
        a = Vec3(
            x=middle.x + across * math.cos(first), y=middle.y + deep * math.sin(first), z=low.z
        );
        b = Vec3(
            x=middle.x + across * math.cos(second), y=middle.y + deep * math.sin(second), z=low.z
        );
        along = b.sub(a);
        normal = Vec3(x=along.y, y=-along.x).normalized();
        sides.append(
            Side(
                plane=Plane3(normal=normal, dist=normal.dot(a)),
                material=material,
                mapping=classic_mapping(normal, 0.0, 0.0, 0.0, 1.0, 1.0),
            ),
        );
    }
    return sides;
}

impl wedge_sides(low: Vec3, high: Vec3, material: str = "") -> list[Side] {
    slope = Vec3(y=-(high.z - low.z), z=high.y - low.y).normalized();
    faces = [
        (Vec3(x=1.0), high.x),
        (Vec3(x=-1.0), -low.x),
        (Vec3(y=1.0), high.y),
        (Vec3(z=-1.0), -low.z),
        (slope, slope.dot(Vec3(x=low.x, y=low.y, z=low.z))),
    ];
    sides: list[Side] = [];
    for (normal, dist) in faces {
        sides.append(
            Side(
                plane=Plane3(normal=normal, dist=dist),
                material=material,
                mapping=classic_mapping(normal, 0.0, 0.0, 0.0, 1.0, 1.0),
            ),
        );
    }
    return sides;
}
