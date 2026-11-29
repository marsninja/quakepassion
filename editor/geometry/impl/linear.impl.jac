impl settled(value: float) -> float {
    nearest = float(round(value));
    return nearest if abs(value - nearest) < 0.0000001 else value;
}

impl settled_vector(vector: Vec3) -> Vec3 {
    return Vec3(x=settled(vector.x), y=settled(vector.y), z=settled(vector.z));
}

impl unit(axis: int) -> Vec3 {
    if axis == 0 {
        return Vec3(x=1.0);
    }
    if axis == 1 {
        return Vec3(y=1.0);
    }
    return Vec3(z=1.0);
}

impl along_axis(vector: Vec3, axis: int) -> float {
    if axis == 0 {
        return vector.x;
    }
    if axis == 1 {
        return vector.y;
    }
    return vector.z;
}

impl Linear.carry(vector: Vec3) -> Vec3 {
    return self.x.scale(vector.x).add(self.y.scale(vector.y)).add(self.z.scale(vector.z));
}

impl Linear.volume -> float {
    return self.x.dot(self.y.cross(self.z));
}

impl Linear.followed(later: Linear) -> Linear {
    return Linear(x=later.carry(self.x), y=later.carry(self.y), z=later.carry(self.z));
}

impl Linear.slopes -> Linear | None {
    size = self.volume();
    if abs(size) < 0.000000001 {
        return None;
    }
    return Linear(
        x=self.y.cross(self.z).scale(1.0 / size),
        y=self.z.cross(self.x).scale(1.0 / size),
        z=self.x.cross(self.y).scale(1.0 / size),
    );
}

impl Linear.back -> Linear | None {
    rows = self.slopes();
    if rows is None {
        return None;
    }
    return Linear(
        x=Vec3(x=rows.x.x, y=rows.y.x, z=rows.z.x),
        y=Vec3(x=rows.x.y, y=rows.y.y, z=rows.z.y),
        z=Vec3(x=rows.x.z, y=rows.y.z, z=rows.z.z),
    );
}

impl Linear.idle -> bool {
    return self.x.sub(Vec3(x=1.0)).length()
        + self.y.sub(Vec3(y=1.0)).length()
        + self.z.sub(Vec3(z=1.0)).length()
        < 0.0000001;
}

impl linear_turn(first: int, second: int, degrees: float) -> Linear {
    angle = math.radians(degrees);
    made = Linear();
    toward = settled_vector(
        unit(first).scale(math.cos(angle)).add(unit(second).scale(math.sin(angle)))
    );
    across = settled_vector(
        unit(second).scale(math.cos(angle)).sub(unit(first).scale(math.sin(angle)))
    );
    for (axis, image) in [(first, toward), (second, across)] {
        if axis == 0 {
            made.x = image;
        } elif axis == 1 {
            made.y = image;
        } else {
            made.z = image;
        }
    }
    return made;
}

impl linear_size(factors: Vec3) -> Linear {
    return Linear(x=Vec3(x=factors.x), y=Vec3(y=factors.y), z=Vec3(z=factors.z));
}

impl linear_shear(along: int, across: int, amount: float) -> Linear {
    made = Linear();
    if along == across {
        return made;
    }
    leaning = unit(across).add(unit(along).scale(amount));
    if across == 0 {
        made.x = leaning;
    } elif across == 1 {
        made.y = leaning;
    } else {
        made.z = leaning;
    }
    return made;
}

impl linear_text(change: Linear) -> str {
    words: list[str] = [];
    for image in [change.x, change.y, change.z] {
        for value in [image.x, image.y, image.z] {
            words.append(str(int(value)) if value == float(int(value)) else str(round(value, 9)));
        }
    }
    return " ".join(words);
}

impl linear_from(words: list[str]) -> Linear | None {
    if len(words) != 9 {
        return None;
    }
    numbers: list[float] = [];
    for word in words {
        try {
            numbers.append(float(word));
        } except ValueError {
            return None;
        }
    }
    return Linear(
        x=Vec3(x=numbers[0], y=numbers[1], z=numbers[2]),
        y=Vec3(x=numbers[3], y=numbers[4], z=numbers[5]),
        z=Vec3(x=numbers[6], y=numbers[7], z=numbers[8]),
    );
}

impl point_remapped(point: Vec3, pivot: Vec3, change: Linear) -> Vec3 {
    return pivot.add(change.carry(point.sub(pivot)));
}

impl side_remapped(side: Side, pivot: Vec3, change: Linear) -> Side | None {
    slopes = change.slopes();
    if slopes is None {
        return None;
    }
    old = side.plane;
    leaning = slopes.carry(old.normal);
    if leaning.length() < 0.000001 {
        return None;
    }
    normal = settled_vector(leaning.normalized());
    carried = point_remapped(old.normal.scale(old.dist), pivot, change);
    mapping = side.mapping;
    s_after = slopes.carry(mapping.s_axis);
    t_after = slopes.carry(mapping.t_axis);
    s_long = s_after.length();
    t_long = t_after.length();
    laid = mapping;
    if s_long > 0.000001 and t_long > 0.000001 {
        laid = Mapping(
            s_axis=settled_vector(s_after.scale(1.0 / s_long)),
            t_axis=settled_vector(t_after.scale(1.0 / t_long)),
            s_shift=mapping.s_shift
                + (pivot.dot(mapping.s_axis) - pivot.dot(s_after)) / mapping.s_scale,
            t_shift=mapping.t_shift
                + (pivot.dot(mapping.t_axis) - pivot.dot(t_after)) / mapping.t_scale,
            s_scale=mapping.s_scale / s_long,
            t_scale=mapping.t_scale / t_long,
            rotation=mapping.rotation,
        );
    }
    return Side(
        plane=Plane3(normal=normal, dist=settled(normal.dot(carried))),
        material=side.material,
        mapping=laid,
        contents=side.contents,
        flags=side.flags,
        value=side.value,
    );
}

impl sides_remapped(sides: list[Side], pivot: Vec3, change: Linear) -> list[Side] {
    made: list[Side] = [];
    for side in sides {
        moved = side_remapped(side, pivot, change);
        if moved is None {
            return [];
        }
        made.append(moved);
    }
    return made;
}

impl BoxDrag.idle -> bool {
    return self.change.idle() and self.move.length() < 0.0000001;
}

impl box_part(low: Vec3, high: Vec3, across: int, up: int, part: int) -> Vec3 {
    middle = low.add(high).scale(0.5);
    half = high.sub(low).scale(0.5);
    return middle.add(unit(across).scale(float(part % 3 - 1) * along_axis(half, across))).add(
        unit(up).scale(float(part // 3 - 1) * along_axis(half, up))
    );
}

impl sound_factor(wanted: float) -> float {
    return max(0.01, wanted);
}

impl box_drag(
    low: Vec3,
    high: Vec3,
    across: int,
    up: int,
    part: int,
    toward: Vec3,
    how: str = "",
    turn_step: float = 0.0,
) -> BoxDrag {
    middle = low.add(high).scale(0.5);
    half = high.sub(low).scale(0.5);
    wide = along_axis(half, across);
    tall = along_axis(half, up);
    column = part % 3 - 1;
    row = part // 3 - 1;
    reach = toward.sub(middle);
    h = along_axis(reach, across);
    v = along_axis(reach, up);
    if column == 0 and row == 0 {
        return BoxDrag(move=unit(across).scale(h).add(unit(up).scale(v)), label="Move");
    }
    if wide < 0.0001 or tall < 0.0001 {
        return BoxDrag();
    }
    grab_h = float(column) * wide;
    grab_v = float(row) * tall;
    far = middle.sub(unit(across).scale(grab_h)).sub(unit(up).scale(grab_v));
    if column != 0 and row != 0 {
        if how == "size" {
            sized = Linear();
            wider = unit(across).scale(sound_factor((h + grab_h) / (2.0 * grab_h)));
            taller = unit(up).scale(sound_factor((v + grab_v) / (2.0 * grab_v)));
            for (axis, image) in [(across, wider), (up, taller)] {
                if axis == 0 {
                    sized.x = image;
                } elif axis == 1 {
                    sized.y = image;
                } else {
                    sized.z = image;
                }
            }
            return BoxDrag(change=sized, pivot=far, label="Stretch");
        }
        if abs(h) + abs(v) < 0.0001 {
            return BoxDrag();
        }
        degrees = math.degrees(math.atan2(v, h) - math.atan2(grab_v, grab_h));
        if turn_step > 0.0 {
            degrees = float(round(degrees / turn_step)) * turn_step;
        }
        turned = linear_turn(across, up, degrees);
        if how == "turn" {
            return BoxDrag(change=turned, pivot=middle, label="Turn");
        }
        grown = sound_factor(
            math.sqrt(h * h + v * v) / math.sqrt(grab_h * grab_h + grab_v * grab_v)
        );
        both = linear_size(Vec3(x=grown, y=grown, z=grown)).followed(turned);
        return BoxDrag(
            change=both, pivot=middle, label="Turn" if abs(grown - 1.0) < 0.0001 else "Stretch"
        );
    }
    out = across if column != 0 else up;
    run = up if column != 0 else across;
    grab = grab_h if column != 0 else grab_v;
    pushed = (h if column != 0 else v) - grab;
    slid = v if column != 0 else h;
    shears = how == "shear" or (how != "size" and abs(slid) > abs(pushed));
    if shears {
        return BoxDrag(
            change=linear_shear(run, out, slid / (2.0 * grab)), pivot=far, label="Shear"
        );
    }
    one = Linear();
    image = unit(out).scale(sound_factor((pushed + 2.0 * grab) / (2.0 * grab)));
    if out == 0 {
        one.x = image;
    } elif out == 1 {
        one.y = image;
    } else {
        one.z = image;
    }
    return BoxDrag(change=one, pivot=far, label="Stretch");
}
