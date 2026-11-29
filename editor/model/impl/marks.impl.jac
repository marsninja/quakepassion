impl mark_lines(at: Vec3, reach: float, style: str = "cross") -> list[list[Vec3]] {
    lines: list[list[Vec3]] = [];
    if style == "box" {
        signs = [-1.0, 1.0];
        for a in signs {
            for b in signs {
                lines.append([
                    at.add(Vec3(x=-reach, y=a * reach, z=b * reach)),
                    at.add(Vec3(x=reach, y=a * reach, z=b * reach)),
                ]);
                lines.append([
                    at.add(Vec3(x=a * reach, y=-reach, z=b * reach)),
                    at.add(Vec3(x=a * reach, y=reach, z=b * reach)),
                ]);
                lines.append([
                    at.add(Vec3(x=a * reach, y=b * reach, z=-reach)),
                    at.add(Vec3(x=a * reach, y=b * reach, z=reach)),
                ]);
            }
        }
        return lines;
    }
    tips = [Vec3(x=reach), Vec3(y=reach), Vec3(z=reach)];
    if style == "diamond" {
        for first in range(3) {
            for second in range(first + 1, 3) {
                for a in [-1.0, 1.0] {
                    for b in [-1.0, 1.0] {
                        lines.append([at.add(tips[first].scale(a)), at.add(tips[second].scale(b))]);
                    }
                }
            }
        }
        return lines;
    }
    for tip in tips {
        lines.append([at.sub(tip), at.add(tip)]);
    }
    return lines;
}

impl picks_middle(points: list[Vec3], picks: list[int]) -> Vec3 {
    total = Vec3();
    count = 0;
    for index in picks {
        if index >= 0 and index < len(points) {
            total = total.add(points[index]);
            count += 1;
        }
    }
    return total.scale(1.0 / float(count)) if count > 0 else Vec3();
}

impl handle_tips(middle: Vec3, reach: float) -> list[Vec3] {
    return [middle.add(Vec3(x=reach)), middle.add(Vec3(y=reach)), middle.add(Vec3(z=reach))];
}

impl drag_along(moved: Vec3, axis: int) -> Vec3 {
    if axis == 0 {
        return Vec3(x=moved.x);
    }
    if axis == 1 {
        return Vec3(y=moved.y);
    }
    if axis == 2 {
        return Vec3(z=moved.z);
    }
    return moved;
}

impl drag_kept(moved: Vec3, locked: str) -> Vec3 {
    held = locked.lower();
    return Vec3(
        x=0.0 if "x" in held else moved.x,
        y=0.0 if "y" in held else moved.y,
        z=0.0 if "z" in held else moved.z,
    );
}

impl locked_axes(word: str) -> str {
    said = word.lower();
    for letter in said {
        if letter not in "xyz" {
            return "";
        }
    }
    return "".join([axis for axis in ["x", "y", "z"] if axis in said]);
}

impl tints_carried(before: list[Vec3], tints: list[int], after: list[Vec3]) -> list[int] {
    if len(tints) == 0 or len(before) == 0 {
        return [];
    }
    carried: list[int] = [];
    for (index, point) in enumerate(after) {
        if index < len(before)
            and index < len(tints)
            and before[index].sub(point).length() < 0.0001
        {
            carried.append(tints[index]);
            continue;
        }
        nearest = -1;
        least = 0.0;
        for (other, was) in enumerate(before) {
            away = was.sub(point).length();
            if other < len(tints) and (nearest < 0 or away < least) {
                nearest = other;
                least = away;
            }
        }
        carried.append(tints[nearest] if nearest >= 0 else -1);
    }
    return carried;
}

impl tint_word(tint: int) -> str {
    if tint < 0 {
        return "none";
    }
    digits = "0123456789abcdef";
    word = "";
    for place in range(6) {
        word = digits[(tint >> (4 * place)) & 15] + word;
    }
    return word;
}

impl word_tint(word: str) -> int {
    letters = word.strip().lower().lstrip("#");
    if len(letters) != 6 {
        return -1;
    }
    value = 0;
    for letter in letters {
        at = "0123456789abcdef".find(letter);
        if at < 0 {
            return -1;
        }
        value = value * 16 + at;
    }
    return value;
}

impl face_light(normal: Vec3) -> float {
    toward = Vec3(x=0.38, y=0.28, z=0.88);
    return 0.35 + 0.65 * max(0.0, normal.dot(toward) / toward.length());
}
