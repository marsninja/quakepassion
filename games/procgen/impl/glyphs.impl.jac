impl glyph_strokes(character: str) -> list[list[tuple[float, float]]] {
    key = character;
    small = False;
    if character >= "a" and character <= "z" {
        key = character.upper();
        small = True;
    }
    text = GLYPHS.get(key, "");
    strokes: list[list[tuple[float, float]]] = [];
    if not text {
        return strokes;
    }
    for part in text.split(";") {
        points: list[tuple[float, float]] = [];
        for pair in part.split() {
            xy = pair.split(",");
            x = float(xy[0]);
            y = float(xy[1]);
            if small {
                x = 0.5 + x * 0.75;
                y = 2.0 + y * (4.0 / 6.0);
            }
            points.append((x, y));
        }
        strokes.append(points);
    }
    return strokes;
}

impl draw_glyph(into: Field, character: str, x: float, y: float, unit: float, width: float) {
    placed: list[list[tuple[float, float]]] = [];
    for points in glyph_strokes(character) {
        placed.append([(x + px * unit, y + py * unit) for (px, py) in points]);
    }
    if placed {
        stroke(into, placed, width);
    }
}

impl draw_text(into: Field, text: str, x: float, y: float, unit: float, width: float) -> float {
    at = x;
    for character in text {
        draw_glyph(into, character, at, y, unit, width);
        at += unit * 6.0;
    }
    return at;
}

impl text_width(text: str, unit: float) -> float {
    return float(len(text)) * unit * 6.0 - unit * 2.0;
}

impl text_mask(text: str, w: int, h: int, fill: float = 0.8) -> Field {
    made = Field(w=w, h=h);
    if not text {
        return made;
    }
    unit = min(float(w) * fill / max(1.0, float(len(text)) * 6.0 - 2.0), float(h) * fill / 7.0);
    width = max(1.0, unit * 1.1);
    x = (float(w) - text_width(text, unit)) * 0.5;
    y = (float(h) - unit * 6.0) * 0.5;
    draw_text(made, text, x, y, unit, width);
    return made;
}
