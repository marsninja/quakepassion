impl plane_frame(normal: Vec3) -> list[Vec3] {
    seed = Vec3(z=1.0) if abs(normal.z) < 0.9 else Vec3(x=1.0);
    first = seed.cross(normal).normalized();
    return [first, normal.cross(first)];
}

impl turned_in(vector: Vec3, normal: Vec3, angle: float) -> Vec3 {
    return vector.scale(math.cos(angle)).add(normal.cross(vector).scale(math.sin(angle)));
}

impl onto_plane(plane: Plane3, point: Vec3) -> Vec3 {
    return point.sub(plane.normal.scale(plane.side(point)));
}

impl lay_arms(normal: Vec3, mapping: Mapping, wide: float, tall: float) -> list[Vec3] | None {
    frame = plane_frame(normal);
    s_scale = mapping.s_scale if mapping.s_scale != 0.0 else 1.0;
    t_scale = mapping.t_scale if mapping.t_scale != 0.0 else 1.0;
    s_first = frame[0].dot(mapping.s_axis) / s_scale;
    s_second = frame[1].dot(mapping.s_axis) / s_scale;
    t_first = frame[0].dot(mapping.t_axis) / t_scale;
    t_second = frame[1].dot(mapping.t_axis) / t_scale;
    cross = s_first * t_second - s_second * t_first;
    if abs(cross) < 0.000000001 {
        return None;
    }
    return [
        frame[0].scale(wide * t_second / cross).sub(frame[1].scale(wide * t_first / cross)),
        frame[1].scale(tall * s_first / cross).sub(frame[0].scale(tall * s_second / cross)),
    ];
}

impl swept_between(first: Vec3, second: Vec3, normal: Vec3) -> float {
    return math.degrees(math.atan2(normal.dot(first.cross(second)), first.dot(second)));
}

impl lay_dragged(
    plane: Plane3,
    mapping: Mapping,
    anchor: Vec3,
    sizes: list[float],
    part: int,
    toward: Vec3,
    how: str = "",
    turn_step: float = 0.0,
) -> Mapping | None {
    arms = lay_arms(plane.normal, mapping, sizes[0], sizes[1]);
    if arms is None or part < 0 or part > 2 {
        return None;
    }
    stand = onto_plane(plane, anchor);
    goal = onto_plane(plane, toward);
    made: Mapping | None = None;
    if part == 0 {
        gone = goal.sub(stand);
        made = mapping_slid(
            mapping,
            -gone.dot(mapping.s_axis) / (mapping.s_scale if mapping.s_scale != 0.0 else 1.0),
            -gone.dot(mapping.t_axis) / (mapping.t_scale if mapping.t_scale != 0.0 else 1.0),
        );
    } else {
        held = arms[part - 1];
        other = arms[2 - part];
        reach = goal.sub(stand);
        if reach.length() < 0.01 or held.length() < 0.000001 {
            return None;
        }
        swept = swept_between(held, reach, plane.normal);
        if turn_step > 0.0 {
            swept = float(round(swept / turn_step)) * turn_step;
        }
        if how == "turn" {
            held = turned_in(held, plane.normal, math.radians(swept));
            other = turned_in(other, plane.normal, math.radians(swept));
        } elif how == "size" {
            held = held.scale(max(0.01, reach.dot(held) / held.dot(held)));
        } else {
            held = turned_in(held, plane.normal, math.radians(swept)).scale(
                reach.length() / held.length()
            );
        }
        at = mapping_place(mapping, stand);
        first = held if part == 1 else other;
        second = other if part == 1 else held;
        made = mapping_through(
            [stand, stand.add(first), stand.add(second)],
            [at[0], at[1], at[0] + sizes[0], at[1], at[0], at[1] + sizes[1]],
        );
    }
    if made is None or mapping_same(made, mapping) {
        return None;
    }
    return made;
}
