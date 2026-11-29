impl frame_after(frame: int, first: int, last: int, count: int, loops: bool = True) -> int {
    if count <= 0 {
        return 0;
    }
    low = first;
    high = last if last >= 0 else count - 1;
    if low < 0 or high >= count or low > high {
        low = 0;
        high = count - 1;
    }
    if frame < low or frame > high {
        return low;
    }
    if frame == high {
        return low if loops else high;
    }
    return frame + 1;
}

impl edges_between(
    first: list[list[Vec3]], second: list[list[Vec3]], share: float
) -> list[list[Vec3]] {
    if len(first) != len(second) or share <= 0.0 {
        return first;
    }
    part = min(1.0, share);
    return [
        [first[index][0].lerp(second[index][0], part), first[index][1].lerp(second[index][1], part)]
        for index in range(len(first))
    ];
}

impl facing_edges(model: AnimatedModel, frame: int, eye: Vec3) -> list[list[Vec3]] {
    found: list[list[Vec3]] = [];
    for surface in model.surfaces {
        if len(surface.frames) == 0 {
            continue;
        }
        points = surface.frames[max(0, min(frame, len(surface.frames) - 1))].vertices;
        seen: dict[int, bool] = {};
        count = len(points);
        for t in range(len(surface.indices) // 3) {
            a = surface.indices[t * 3];
            b = surface.indices[t * 3 + 1];
            c = surface.indices[t * 3 + 2];
            if min(a, min(b, c)) < 0 or max(a, max(b, c)) >= count {
                continue;
            }
            outward = points[c].sub(points[a]).cross(points[b].sub(points[a]));
            if outward.dot(eye.sub(points[a])) <= 0.0 {
                continue;
            }
            for (near, far) in [(a, b), (b, c), (c, a)] {
                key = min(near, far) * count + max(near, far);
                if key not in seen {
                    seen[key] = True;
                    found.append([points[near], points[far]]);
                }
            }
        }
    }
    return found;
}

impl box_corners(low: Vec3, high: Vec3) -> list[Vec3] {
    return [
        Vec3(x=low.x, y=low.y, z=low.z),
        Vec3(x=high.x, y=low.y, z=low.z),
        Vec3(x=high.x, y=high.y, z=low.z),
        Vec3(x=low.x, y=high.y, z=low.z),
        Vec3(x=low.x, y=low.y, z=high.z),
        Vec3(x=high.x, y=low.y, z=high.z),
        Vec3(x=high.x, y=high.y, z=high.z),
        Vec3(x=low.x, y=high.y, z=high.z),
    ];
}

impl box_mesh(low: Vec3, high: Vec3) -> Mesh {
    made = Mesh(points=box_corners(low, high));
    for point in made.points {
        made.uvs.append((point.x - low.x) / max(0.001, high.x - low.x));
        made.uvs.append((point.z - low.z) / max(0.001, high.z - low.z));
    }
    made.corners = [
        0, 2, 1, 0, 3, 2, 4, 5, 6, 4, 6, 7, 0, 1, 5, 0, 5, 4, 1, 2, 6, 1, 6, 5, 2, 3, 7, 2, 7, 6, 3,
        0, 4, 3, 4, 7,
    ];
    return made;
}

impl sequence_range(rows: list[list[float]], number: int, legs: bool) -> list[float] | None {
    if len(rows) < 25 or number < 0 or number >= 25 {
        return None;
    }
    if (legs and number >= 6 and number < 13) or (not legs and number >= 13) {
        return None;
    }
    first = rows[number][0];
    if number >= 13 {
        first -= rows[13][0] - rows[6][0];
    }
    count = max(1.0, abs(rows[number][1]));
    return [
        first,
        first + count - 1.0,
        rows[number][3] if rows[number][3] > 0.0 else 10.0,
        1.0 if rows[number][2] != 0.0 else 0.0,
    ];
}

impl share_stepped(share: float, between: int) -> float {
    if between <= 0 {
        return share;
    }
    return float(int(max(0.0, min(1.0, share)) * float(between + 1))) / float(between + 1);
}

impl box_round(points: list[Vec3]) -> list[Vec3] {
    if len(points) == 0 {
        return [Vec3(), Vec3()];
    }
    low = points[0];
    high = points[0];
    for point in points {
        low = Vec3(x=min(low.x, point.x), y=min(low.y, point.y), z=min(low.z, point.z));
        high = Vec3(x=max(high.x, point.x), y=max(high.y, point.y), z=max(high.z, point.z));
    }
    return [low, high];
}
