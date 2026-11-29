impl heights_text(heights: list[float]) -> str {
    words: list[str] = [];
    for value in heights {
        nearest = float(round(value));
        words.append(str(int(nearest)) if abs(value - nearest) < 0.005 else str(round(value, 2)));
    }
    return " ".join(words);
}

impl heights_from(text: str, cols: int, rows: int) -> list[float] | None {
    found: list[float] = [];
    for word in text.split() {
        try {
            found.append(float(word));
        } except ValueError {
            return None;
        }
    }
    if len(found) != (cols + 1) * (rows + 1) {
        return None;
    }
    return found;
}

impl flat_heights(cols: int, rows: int, height: float = 0.0) -> list[float] {
    return [height for i in range((cols + 1) * (rows + 1))];
}

impl terrain_brushes(
    origin: Vec3,
    cols: int,
    rows: int,
    cell: float,
    heights: list[float],
    base: float = 16.0,
    material: str = "",
    like: list[list[Side]] = [],
    pattern: str = "",
) -> list[list[Side]] {
    made: list[list[Side]] = [];
    if cols < 1 or rows < 1 or len(heights) != (cols + 1) * (rows + 1) {
        return made;
    }
    floor = origin.z;
    for row in range(rows) {
        for col in range(cols) {
            spots: list[Vec3] = [];
            tops: list[float] = [];
            for (dx, dy) in [(0, 0), (1, 0), (1, 1), (0, 1)] {
                spots.append(
                    Vec3(x=origin.x + float(col + dx) * cell, y=origin.y + float(row + dy) * cell)
                );
                tops.append(floor + base + max(0.0, heights[(row + dy) * (cols + 1) + col + dx]));
            }
            crossed = pattern == "other" or (pattern == "alt" and (row + col) % 2 == 1);
            for trio in ([[0, 1, 3], [1, 2, 3]] if crossed else [[0, 1, 2], [0, 2, 3]]) {
                corners: list[Vec3] = [];
                for index in trio {
                    corners.append(Vec3(x=spots[index].x, y=spots[index].y, z=floor));
                    corners.append(Vec3(x=spots[index].x, y=spots[index].y, z=tops[index]));
                }
                made.append(
                    hull_sides(corners, like[len(made)] if len(made) < len(like) else [], material)
                );
            }
        }
    }
    return made;
}

impl sculpted(
    heights: list[float],
    origin: Vec3,
    cols: int,
    rows: int,
    cell: float,
    x: float,
    y: float,
    radius: float,
    amount: float,
    how: str = "raise",
) -> list[float] {
    result = list(heights);
    if radius <= 0.0 or len(heights) != (cols + 1) * (rows + 1) {
        return result;
    }
    for row in range(rows + 1) {
        for col in range(cols + 1) {
            away = math.sqrt(
                (origin.x + float(col) * cell - x) ** 2 + (origin.y + float(row) * cell - y) ** 2
            );
            if away >= radius {
                continue;
            }
            weight = 0.5 + 0.5 * math.cos(math.pi * away / radius);
            index = row * (cols + 1) + col;
            was = heights[index];
            now = was;
            if how == "raise" {
                now = was + amount * weight;
            } elif how == "flatten" {
                now = was + (amount - was) * weight;
            } elif how == "smooth" {
                total = 0.0;
                count = 0;
                for (dc, dr) in [(-1, 0), (1, 0), (0, -1), (0, 1)] {
                    if 0 <= col + dc and col + dc <= cols and 0 <= row + dr and row + dr <= rows {
                        total += heights[(row + dr) * (cols + 1) + col + dc];
                        count += 1;
                    }
                }
                if count > 0 {
                    now = was + (total / float(count) - was) * weight * max(0.0, min(1.0, amount));
                }
            } elif how == "erode" {
                lowest = was;
                for (dc, dr) in [(-1, 0), (1, 0), (0, -1), (0, 1)] {
                    if 0 <= col + dc and col + dc <= cols and 0 <= row + dr and row + dr <= rows {
                        lowest = min(lowest, heights[(row + dr) * (cols + 1) + col + dc]);
                    }
                }
                now = was - weight * min(abs(amount), (was - lowest) * 0.5);
            } elif how == "noise" {
                seed = (col * 73856093) ^ (row * 19349663);
                now = was + amount * weight * (float(seed % 2001) / 1000.0 - 1.0);
            }
            result[index] = max(0.0, float(round(now)));
        }
    }
    return result;
}

impl lifted(
    heights: list[float],
    origin: Vec3,
    cols: int,
    rows: int,
    cell: float,
    low: Vec3,
    high: Vec3,
    amount: float,
    falloff: float = 0.0,
) -> list[float] {
    result = list(heights);
    if len(heights) != (cols + 1) * (rows + 1) {
        return result;
    }
    for row in range(rows + 1) {
        for col in range(cols + 1) {
            x = origin.x + float(col) * cell;
            y = origin.y + float(row) * cell;
            out_x = max(0.0, max(low.x - x, x - high.x));
            out_y = max(0.0, max(low.y - y, y - high.y));
            away = math.sqrt(out_x * out_x + out_y * out_y);
            share = 1.0;
            if away > 0.001 {
                share = 1.0 - away / falloff if falloff > 0.0 and away < falloff else 0.0;
            }
            if share > 0.0 {
                index = row * (cols + 1) + col;
                result[index] = max(0.0, float(round(heights[index] + amount * share)));
            }
        }
    }
    return result;
}

impl heights_image(heights: list[float], cols: int, rows: int) -> str {
    tallest = 1.0;
    for value in heights {
        tallest = max(tallest, value);
    }
    lines = ["P2", str(cols + 1) + " " + str(rows + 1), "255"];
    for row in range(rows, -1, -1) {
        lines.append(
            " ".join([
                str(int(round(heights[row * (cols + 1) + col] / tallest * 255.0)))
                for col in range(cols + 1)
            ]),
        );
    }
    return "\n".join(lines) + "\n";
}

impl image_heights(data: bytes, tallest: float = 256.0) -> tuple[int, int, list[float]] | None {
    if len(data) < 7 or data[0] != 80 or (data[1] != 50 and data[1] != 53) {
        return None;
    }
    binary = data[1] == 53;
    numbers: list[int] = [];
    at = 2;
    while len(numbers) < 3 and at < len(data) {
        if data[at] == 35 {
            while at < len(data) and data[at] != 10 {
                at += 1;
            }
            continue;
        }
        if data[at] < 48 or data[at] > 57 {
            at += 1;
            continue;
        }
        value = 0;
        while at < len(data) and data[at] >= 48 and data[at] <= 57 {
            value = value * 10 + (data[at] - 48);
            at += 1;
        }
        numbers.append(value);
    }
    if len(numbers) < 3 or numbers[0] < 2 or numbers[1] < 2 or numbers[2] < 1 {
        return None;
    }
    wide = numbers[0];
    tall = numbers[1];
    values: list[int] = [];
    if binary {
        at += 1;
        if len(data) - at < wide * tall {
            return None;
        }
        for i in range(wide * tall) {
            values.append(data[at + i]);
        }
    } else {
        while len(values) < wide * tall and at < len(data) {
            if data[at] < 48 or data[at] > 57 {
                at += 1;
                continue;
            }
            value = 0;
            while at < len(data) and data[at] >= 48 and data[at] <= 57 {
                value = value * 10 + (data[at] - 48);
                at += 1;
            }
            values.append(value);
        }
        if len(values) < wide * tall {
            return None;
        }
    }
    heights: list[float] = [0.0 for i in range(wide * tall)];
    for row in range(tall) {
        for col in range(wide) {
            heights[(tall - 1 - row) * wide + col] = float(
                round(float(values[row * wide + col]) / float(numbers[2]) * tallest)
            );
        }
    }
    return (wide - 1, tall - 1, heights);
}

impl falloff_of(word: str, wide: float, deep: float) -> float {
    text = word.strip();
    share = text.endswith("%");
    if share {
        text = text[:-1];
    }
    try {
        amount = float(text);
    } except ValueError {
        return 0.0;
    }
    if amount <= 0.0 {
        return 0.0;
    }
    return amount * min(abs(wide), abs(deep)) / 100.0 if share else amount;
}
