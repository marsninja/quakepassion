impl shared_run(a0: Vec3, a1: Vec3, b0: Vec3, b1: Vec3, slack: float) -> float {
    along = a1.sub(a0);
    long = along.length();
    if long < slack {
        return 0.0;
    }
    way = along.scale(1.0 / long);
    for end in [b0, b1] {
        off = end.sub(a0);
        if off.sub(way.scale(off.dot(way))).length() > slack {
            return 0.0;
        }
    }
    first = b0.sub(a0).dot(way);
    second = b1.sub(a0).dot(way);
    return min(long, max(first, second)) - max(0.0, min(first, second));
}

impl inside_outline(point: Vec3, outline: list[Vec3], slack: float) -> bool {
    count = len(outline);
    if count < 3 {
        return False;
    }
    facing = outline[1].sub(outline[0]).cross(outline[2].sub(outline[0]));
    for at in range(count) {
        rim = outline[(at + 1) % count].sub(outline[at]);
        if rim.cross(point.sub(outline[at])).dot(facing) <= slack {
            return False;
        }
    }
    return True;
}

impl outlines_adjoin(first: list[Vec3], second: list[Vec3], slack: float = 0.05) -> bool {
    if len(first) < 3 or len(second) < 3 {
        return False;
    }
    for at in range(len(first)) {
        for other in range(len(second)) {
            if shared_run(
                first[at],
                first[(at + 1) % len(first)],
                second[other],
                second[(other + 1) % len(second)],
                slack,
            )
                > slack * 4.0
            {
                return True;
            }
        }
    }
    for (inner, outer) in [(first, second), (second, first)] {
        middle = Vec3();
        for corner in inner {
            middle = middle.add(corner);
            if inside_outline(corner, outer, slack) {
                return True;
            }
        }
        if inside_outline(middle.scale(1.0 / float(len(inner))), outer, slack) {
            return True;
        }
    }
    facing = first[1].sub(first[0]).cross(first[2].sub(first[0]));
    for at in range(len(first)) {
        a0 = first[at];
        a1 = first[(at + 1) % len(first)];
        for other in range(len(second)) {
            b0 = second[other];
            b1 = second[(other + 1) % len(second)];
            one = b1.sub(b0).cross(a0.sub(b0)).dot(facing);
            two = b1.sub(b0).cross(a1.sub(b0)).dot(facing);
            three = a1.sub(a0).cross(b0.sub(a0)).dot(facing);
            four = a1.sub(a0).cross(b1.sub(a0)).dot(facing);
            if ((one > slack and two < -slack) or (one < -slack and two > slack))
                and ((three > slack and four < -slack) or (three < -slack and four > slack))
            {
                return True;
            }
        }
    }
    return False;
}

impl faces_beside(outlines: list[list[Vec3]], side: int, slack: float = 0.05) -> list[int] {
    found: list[int] = [];
    if side < 0 or side >= len(outlines) or len(outlines[side]) < 3 {
        return found;
    }
    mine = outlines[side];
    for (other, outline) in enumerate(outlines) {
        if other == side or len(outline) < 3 {
            continue;
        }
        touching = False;
        for at in range(len(mine)) {
            for place in range(len(outline)) {
                if shared_run(
                    mine[at],
                    mine[(at + 1) % len(mine)],
                    outline[place],
                    outline[(place + 1) % len(outline)],
                    slack,
                )
                    > slack * 4.0
                {
                    touching = True;
                }
            }
        }
        if touching {
            found.append(other);
        }
    }
    return found;
}

impl sides_used(outlines: list[list[Vec3]]) -> list[int] {
    return [index for (index, outline) in enumerate(outlines) if len(outline) >= 3];
}
