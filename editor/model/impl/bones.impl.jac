impl swung(vector: Vec3, axis: Vec3, angle: float) -> Vec3 {
    cosine = math.cos(angle);
    sine = math.sin(angle);
    return vector.scale(cosine).add(axis.cross(vector).scale(sine)).add(
        axis.scale(axis.dot(vector) * (1.0 - cosine))
    );
}

impl point_swung(point: Vec3, pivot: Vec3, axis: Vec3, degrees: float) -> Vec3 {
    long = axis.length();
    if long < 0.000001 {
        return point;
    }
    return pivot.add(swung(point.sub(pivot), axis.scale(1.0 / long), math.radians(degrees)));
}

impl points_swung(
    points: list[Vec3],
    held: list[int],
    weights: list[float],
    pivot: Vec3,
    axis: Vec3,
    degrees: float,
) -> list[Vec3] {
    made = list(points);
    for (place, index) in enumerate(held) {
        if index < 0 or index >= len(made) {
            continue;
        }
        share = weights[place] if place < len(weights) else 1.0;
        gone = point_swung(made[index], pivot, axis, degrees).sub(made[index]);
        made[index] = made[index].add(gone.scale(share));
    }
    return made;
}

impl points_carried(
    points: list[Vec3], held: list[int], weights: list[float], delta: Vec3
) -> list[Vec3] {
    made = list(points);
    for (place, index) in enumerate(held) {
        if index < 0 or index >= len(made) {
            continue;
        }
        made[index] = made[index].add(delta.scale(weights[place] if place < len(weights) else 1.0));
    }
    return made;
}

impl grip_with(
    held: list[int], weights: list[float], more: list[int], weight: float
) -> tuple[list[int], list[float]] {
    share = max(0.0, min(1.0, weight));
    kept: dict[int, float] = {};
    for (place, index) in enumerate(held) {
        kept[index] = weights[place] if place < len(weights) else 1.0;
    }
    for index in more {
        if index >= 0 {
            kept[index] = share;
        }
    }
    order = sorted([index for index in kept.keys() if kept[index] > 0.0]);
    return (order, [kept[index] for index in order]);
}

impl grip_without(
    held: list[int], weights: list[float], fewer: list[int]
) -> tuple[list[int], list[float]] {
    order: list[int] = [];
    shares: list[float] = [];
    for (place, index) in enumerate(held) {
        if index not in fewer {
            order.append(index);
            shares.append(weights[place] if place < len(weights) else 1.0);
        }
    }
    return (order, shares);
}

impl grip_share(held: list[int], weights: list[float], point: int) -> float {
    for (place, index) in enumerate(held) {
        if index == point {
            return weights[place] if place < len(weights) else 1.0;
        }
    }
    return 0.0;
}

impl shares_beside(taken: float, others: list[float]) -> list[float] {
    room = max(0.0, 1.0 - max(0.0, min(1.0, taken)));
    total = 0.0;
    for share in others {
        total += max(0.0, share);
    }
    if total <= room + 0.000001 {
        return [max(0.0, share) for share in others];
    }
    return [max(0.0, share) * room / total for share in others];
}

impl bone_distance(head: Vec3, tail: Vec3, point: Vec3) -> float {
    along = tail.sub(head);
    long = along.dot(along);
    if long < 0.000001 {
        return point.sub(head).length();
    }
    part = max(0.0, min(1.0, point.sub(head).dot(along) / long));
    return point.sub(head.add(along.scale(part))).length();
}

impl nearest_bones(heads: list[Vec3], tails: list[Vec3], points: list[Vec3]) -> list[int] {
    found: list[int] = [];
    for point in points {
        best = -1;
        least = 0.0;
        for index in range(min(len(heads), len(tails))) {
            away = bone_distance(heads[index], tails[index], point);
            if best < 0 or away < least - 0.000001 {
                best = index;
                least = away;
            }
        }
        found.append(best);
    }
    return found;
}

impl frames_spread(
    poses: list[list[Vec3]], first: int, last: int, only: list[int] = []
) -> list[list[Vec3]] {
    made = [list(pose) for pose in poses];
    if first < 0
        or last >= len(poses)
        or last - first < 2
        or len(poses[first]) != len(poses[last])
    {
        return made;
    }
    wanted = only if len(only) > 0 else list(range(len(poses[first])));
    for frame in range(first + 1, last) {
        if len(made[frame]) != len(poses[first]) {
            continue;
        }
        part = float(frame - first) / float(last - first);
        for index in wanted {
            if index >= 0 and index < len(made[frame]) {
                made[frame][index] = poses[first][index].lerp(poses[last][index], part);
            }
        }
    }
    return made;
}

impl tint_mixed(tints: list[int], weights: list[float], plain: int) -> int {
    red = 0.0;
    green = 0.0;
    blue = 0.0;
    total = 0.0;
    for (place, tint) in enumerate(tints) {
        share = max(0.0, weights[place] if place < len(weights) else 0.0);
        red += float((tint >> 16) & 255) * share;
        green += float((tint >> 8) & 255) * share;
        blue += float(tint & 255) * share;
        total += share;
    }
    if total > 1.0 {
        red /= total;
        green /= total;
        blue /= total;
        total = 1.0;
    }
    rest = 1.0 - total;
    red += float((plain >> 16) & 255) * rest;
    green += float((plain >> 8) & 255) * rest;
    blue += float(plain & 255) * rest;
    return (min(255, int(round(red))) << 16)
        | (min(255, int(round(green))) << 8)
        | min(255, int(round(blue)));
}
