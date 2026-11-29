impl map_tokens(text: str) -> list[str] {
    tokens: list[str] = [];
    count = len(text);
    i = 0;
    while i < count {
        c = text[i];
        if c == " " or c == "\t" or c == "\n" or c == "\r" {
            i += 1;
            continue;
        }
        if c == "/" and i + 1 < count and text[i + 1] == "/" {
            while i < count and text[i] != "\n" {
                i += 1;
            }
            continue;
        }
        if c == "\"" {
            close = text.find("\"", i + 1);
            if close < 0 {
                close = count;
            }
            tokens.append("\"" + text[i + 1:close]);
            i = close + 1;
            continue;
        }
        if c == "(" or c == ")" or c == "[" or c == "]" {
            tokens.append(c);
            i += 1;
            continue;
        }
        start = i;
        while i < count and text[i] not in [" ", "\t", "\n", "\r", "(", ")", "[", "]"] {
            i += 1;
        }
        tokens.append(text[start:i]);
    }
    return tokens;
}

impl MapCursor.more -> bool {
    return self.at < len(self.tokens);
}

impl MapCursor.peek -> str {
    return self.tokens[self.at] if self.at < len(self.tokens) else "";
}

impl MapCursor.take -> str {
    word = self.peek();
    self.at += 1;
    return word;
}

impl MapCursor.expect(word: str) {
    found = self.take();
    if found != word {
        raise ValueError("Map: expected " + word + " and found " + (found or "the end"));
    }
}

impl MapCursor.number -> float {
    word = self.take();
    try {
        return float(word);
    } except ValueError {
        raise ValueError("Map: expected a number and found " + (word or "the end"));
    }
}

impl MapCursor.point -> Vec3 {
    self.expect("(");
    x = self.number();
    y = self.number();
    z = self.number();
    self.expect(")");
    return Vec3(x=x, y=y, z=z);
}

impl MapCursor.skip_block {
    depth = 1;
    while self.more() and depth > 0 {
        word = self.take();
        if word == "{" {
            depth += 1;
        } elif word == "}" {
            depth -= 1;
        }
    }
}

impl read_side(cursor: MapCursor, found: MapFile) -> Side | None {
    a = cursor.point();
    b = cursor.point();
    c = cursor.point();
    material = cursor.take();
    if material.startswith("\"") {
        material = material[1:];
    }
    plane = plane_through(a, b, c);
    mapping = Mapping();
    if cursor.peek() == "[" {
        found.form = "valve";
        cursor.expect("[");
        s_axis = Vec3(x=cursor.number(), y=cursor.number(), z=cursor.number());
        s_shift = cursor.number();
        cursor.expect("]");
        cursor.expect("[");
        t_axis = Vec3(x=cursor.number(), y=cursor.number(), z=cursor.number());
        t_shift = cursor.number();
        cursor.expect("]");
        rotation = cursor.number();
        s_scale = cursor.number();
        t_scale = cursor.number();
        mapping = Mapping(
            s_axis=s_axis,
            t_axis=t_axis,
            s_shift=s_shift,
            t_shift=t_shift,
            s_scale=s_scale if s_scale != 0.0 else 1.0,
            t_scale=t_scale if t_scale != 0.0 else 1.0,
            rotation=rotation,
        );
    } else {
        s_shift = cursor.number();
        t_shift = cursor.number();
        rotation = cursor.number();
        s_scale = cursor.number();
        t_scale = cursor.number();
        if plane is not None {
            mapping = classic_mapping(plane.normal, s_shift, t_shift, rotation, s_scale, t_scale);
        }
    }
    side_contents = 0;
    side_flags = 0;
    side_value = 0;
    if cursor.more() and map_number(cursor.peek()) {
        side_contents = int(cursor.number());
        if cursor.more() and map_number(cursor.peek()) {
            side_flags = int(cursor.number());
        }
        if cursor.more() and map_number(cursor.peek()) {
            side_value = int(cursor.number());
        }
    }
    if plane is None {
        return None;
    }
    return Side(
        plane=plane,
        points=[a, b, c],
        material=material,
        mapping=mapping,
        contents=side_contents,
        flags=side_flags,
        value=side_value,
    );
}

impl map_number(word: str) -> bool {
    if not word or word in ["(", ")", "{", "}", "[", "]"] or word.startswith("\"") {
        return False;
    }
    try {
        float(word);
        return True;
    } except ValueError {
        return False;
    }
}

impl read_map(text: str, sizes: dict[str, list[int]] = {}) -> MapFile {
    found = MapFile();
    cursor = MapCursor(tokens=map_tokens(text));
    while cursor.more() {
        cursor.expect("{");
        item = MapItem();
        while cursor.more() and cursor.peek() != "}" {
            word = cursor.take();
            if word.startswith("\"") {
                value = cursor.take();
                if not value.startswith("\"") {
                    raise ValueError("Map: the field " + word[1:] + " has no value");
                }
                item.fields[word[1:]] = value[1:];
            } elif word == "{" {
                if cursor.peek() == "patchDef2" {
                    cursor.take();
                    patch = read_patch(cursor, sizes);
                    cursor.expect("}");
                    if patch is not None {
                        item.patches.append(patch);
                    } else {
                        found.skipped += 1;
                    }
                    continue;
                }
                if cursor.peek() == "brushDef" {
                    cursor.take();
                    primitive = read_primitive(cursor, sizes);
                    cursor.expect("}");
                    found.form = "primitives";
                    if len(primitive) >= 4 {
                        item.brushes.append(primitive);
                    }
                    continue;
                }
                if cursor.peek() != "(" {
                    found.skipped += 1;
                    cursor.skip_block();
                    continue;
                }
                sides: list[Side] = [];
                while cursor.more() and cursor.peek() == "(" {
                    side = read_side(cursor, found);
                    if side is not None {
                        sides.append(side);
                    }
                }
                cursor.expect("}");
                if len(sides) >= 4 {
                    item.brushes.append(sides);
                }
            } else {
                raise ValueError("Map: unexpected " + word + " in an entity");
            }
        }
        cursor.expect("}");
        found.items.append(item);
    }
    return found;
}

impl read_patch(cursor: MapCursor, sizes: dict[str, list[int]] = {}) -> MapPatch | None {
    cursor.expect("{");
    material = cursor.take();
    if material.startswith("\"") {
        material = material[1:];
    }
    cursor.expect("(");
    width = int(cursor.number());
    height = int(cursor.number());
    while cursor.more() and cursor.peek() != ")" {
        cursor.take();
    }
    cursor.expect(")");
    columns: list[list[Vec3]] = [];
    shares: list[list[Vec3]] = [];
    cursor.expect("(");
    while cursor.more() and cursor.peek() == "(" {
        cursor.expect("(");
        column: list[Vec3] = [];
        laid: list[Vec3] = [];
        while cursor.more() and cursor.peek() == "(" {
            cursor.expect("(");
            column.append(Vec3(x=cursor.number(), y=cursor.number(), z=cursor.number()));
            if cursor.more() and map_number(cursor.peek()) {
                across = cursor.number();
                laid.append(
                    Vec3(
                        x=across,
                        y=cursor.number() if cursor.more() and map_number(cursor.peek()) else 0.0,
                    ),
                );
            }
            while cursor.more() and cursor.peek() != ")" {
                cursor.take();
            }
            cursor.expect(")");
        }
        cursor.expect(")");
        columns.append(column);
        shares.append(laid);
    }
    cursor.expect(")");
    cursor.expect("}");
    if width < 3 or height < 3 or width % 2 == 0 or height % 2 == 0 or len(columns) != width {
        return None;
    }
    points: list[Vec3] = [];
    places: list[float] = [];
    size = sizes.get(material, [64, 64]);
    said = len([laid for laid in shares if len(laid) == height]) == width;
    for row in range(height) {
        for (place, column) in enumerate(columns) {
            if len(column) != height {
                return None;
            }
            points.append(column[row]);
            if said {
                places.append(shares[place][row].x * float(size[0]));
                places.append(shares[place][row].y * float(size[1]));
            }
        }
    }
    return MapPatch(width=width, height=height, points=points, material=material, places=places);
}

impl read_primitive(cursor: MapCursor, sizes: dict[str, list[int]] = {}) -> list[Side] {
    sides: list[Side] = [];
    cursor.expect("{");
    while cursor.more() and cursor.peek() == "(" {
        a = cursor.point();
        b = cursor.point();
        c = cursor.point();
        cursor.expect("(");
        matrix: list[float] = [];
        for row in range(2) {
            cursor.expect("(");
            while cursor.more() and cursor.peek() != ")" {
                word = cursor.take();
                if map_number(word) {
                    matrix.append(float(word));
                }
            }
            cursor.expect(")");
        }
        cursor.expect(")");
        material = cursor.take();
        if material.startswith("\"") {
            material = material[1:];
        }
        extras: list[int] = [];
        while cursor.more() and cursor.peek() != "(" and cursor.peek() != "}" {
            word = cursor.take();
            if map_number(word) {
                extras.append(int(float(word)));
            }
        }
        plane = plane_through(a, b, c);
        if plane is not None {
            size = sizes.get(material, [64, 64]);
            sides.append(
                Side(
                    plane=plane,
                    points=[a, b, c],
                    material=material,
                    mapping=mapping_of_primitive(plane, matrix, size[0], size[1]),
                    contents=extras[0] if len(extras) > 0 else 0,
                    flags=extras[1] if len(extras) > 1 else 0,
                    value=extras[2] if len(extras) > 2 else 0,
                ),
            );
        }
    }
    cursor.expect("}");
    return sides;
}

impl map_decimal(value: float) -> str {
    nearest = round(value);
    if abs(value - float(nearest)) < 0.000001 {
        return str(int(nearest));
    }
    text = str(round(value, 6));
    if "e" in text or "E" in text {
        return "0";
    }
    if "." in text {
        text = text.rstrip("0").rstrip(".");
    }
    return text;
}

impl map_fine(value: float) -> str {
    text = str(round(value, 10));
    if "e" in text or "E" in text {
        return "0";
    }
    if "." in text {
        text = text.rstrip("0").rstrip(".");
    }
    return "0" if text in ["-0", ""] else text;
}

impl map_point(point: Vec3) -> str {
    return "( "
        + map_decimal(point.x)
        + " "
        + map_decimal(point.y)
        + " "
        + map_decimal(point.z)
        + " )";
}

impl side_points(side: Side, outline: list[Vec3]) -> list[Vec3] {
    if len(side.points) == 3 {
        return side.points;
    }
    if len(outline) >= 3 {
        return [outline[0], outline[1], outline[2]];
    }
    return [];
}

impl map_materials(items: list[MapItem]) -> list[str] {
    found: list[str] = [];
    for item in items {
        for sides in item.brushes {
            for side in sides {
                if side.material not in found {
                    found.append(side.material);
                }
            }
        }
        for patch in item.patches {
            if patch.material not in found {
                found.append(patch.material);
            }
        }
    }
    return found;
}

impl patch_lines(patch: MapPatch, size: list[int]) -> list[str] {
    lines = ["{", "patchDef2", "{", patch.material or "__TB_empty"];
    lines.append("( " + str(patch.width) + " " + str(patch.height) + " 0 0 0 )");
    lines.append("(");
    said = len(patch.places) == patch.width * patch.height * 2;
    for column in range(patch.width) {
        words = "(";
        for row in range(patch.height) {
            at = row * patch.width + column;
            point = patch.points[at];
            across = patch.places[at * 2] / float(max(1, size[0]))
                if said
                else float(column) / float(max(1, patch.width - 1));
            down = patch.places[at * 2 + 1] / float(max(1, size[1]))
                if said
                else float(row) / float(max(1, patch.height - 1));
            words += " ( "
                + map_decimal(point.x)
                + " "
                + map_decimal(point.y)
                + " "
                + map_decimal(point.z)
                + " "
                + map_fine(across)
                + " "
                + map_fine(down)
                + " )";
        }
        lines.append(words + " )");
    }
    lines.append(")");
    lines.append("}");
    lines.append("}");
    return lines;
}

impl write_map(
    items: list[MapItem],
    form: str = "valve",
    quake2: bool = False,
    comments: bool = True,
    whole: bool = False,
    sizes: dict[str, list[int]] = {},
) -> str {
    lines: list[str] = [];
    if form == "valve" {
        lines.append("// Format: Valve");
    }
    for (index, item) in enumerate(items) {
        if comments {
            lines.append("// entity " + str(index));
        }
        lines.append("{");
        for (key, value) in item.fields.items() {
            if form == "valve" and index == 0 and key == "mapversion" {
                continue;
            }
            lines.append("\"" + key.replace("\"", "") + "\" \"" + value.replace("\"", "") + "\"");
        }
        if form == "valve" and index == 0 {
            lines.append("\"mapversion\" \"220\"");
        }
        for (number, sides) in enumerate(item.brushes) {
            outlines = brush_windings(sides);
            if comments {
                lines.append("// brush " + str(number));
            }
            lines.append("{");
            if form == "primitives" {
                lines.append("brushDef");
                lines.append("{");
            }
            for (which, side) in enumerate(sides) {
                points = side_points(side, outlines[which]);
                if len(points) != 3 {
                    continue;
                }
                mapping = side.mapping;
                if whole {
                    points = [
                        Vec3(
                            x=float(round(point.x)),
                            y=float(round(point.y)),
                            z=float(round(point.z)),
                        )
                        for point in points
                    ];
                }
                if form == "primitives" {
                    size = sizes.get(side.material, [64, 64]);
                    matrix = primitive_of_mapping(side.plane, mapping, size[0], size[1]);
                    lines.append(
                        map_point(points[0])
                            + " "
                            + map_point(points[1])
                            + " "
                            + map_point(points[2])
                            + " ( ( "
                            + map_fine(matrix[0])
                            + " "
                            + map_fine(matrix[1])
                            + " "
                            + map_fine(matrix[2])
                            + " ) ( "
                            + map_fine(matrix[3])
                            + " "
                            + map_fine(matrix[4])
                            + " "
                            + map_fine(matrix[5])
                            + " ) ) "
                            + (side.material or "__TB_empty")
                            + " "
                            + str(side.contents)
                            + " "
                            + str(side.flags)
                            + " "
                            + str(side.value),
                    );
                    continue;
                }
                words = map_point(points[0])
                    + " "
                    + map_point(points[1])
                    + " "
                    + map_point(points[2])
                    + " "
                    + (side.material or "__TB_empty");
                if form == "valve" {
                    words += " [ "
                        + map_decimal(mapping.s_axis.x)
                        + " "
                        + map_decimal(mapping.s_axis.y)
                        + " "
                        + map_decimal(mapping.s_axis.z)
                        + " "
                        + map_decimal(mapping.s_shift)
                        + " ] [ "
                        + map_decimal(mapping.t_axis.x)
                        + " "
                        + map_decimal(mapping.t_axis.y)
                        + " "
                        + map_decimal(mapping.t_axis.z)
                        + " "
                        + map_decimal(mapping.t_shift)
                        + " ]";
                } else {
                    words += " "
                        + map_decimal(mapping.s_shift)
                        + " "
                        + map_decimal(mapping.t_shift);
                }
                words += " "
                    + map_decimal(mapping.rotation)
                    + " "
                    + map_decimal(mapping.s_scale)
                    + " "
                    + map_decimal(mapping.t_scale);
                if quake2 or side.contents != 0 or side.flags != 0 or side.value != 0 {
                    words += " "
                        + str(side.contents)
                        + " "
                        + str(side.flags)
                        + " "
                        + str(side.value);
                }
                lines.append(words);
            }
            if form == "primitives" {
                lines.append("}");
            }
            lines.append("}");
        }
        for patch in item.patches {
            if patch.width * patch.height == len(patch.points)
                and patch.width >= 3
                and patch.height >= 3
            {
                lines.extend(patch_lines(patch, sizes.get(patch.material, [64, 64])));
            }
        }
        lines.append("}");
    }
    return "\n".join(lines) + "\n";
}

impl map_renamed(items: list[MapItem], names: dict[str, str]) -> list[MapItem] {
    made: list[MapItem] = [];
    for item in items {
        brushes: list[list[Side]] = [];
        for sides in item.brushes {
            brushes.append([
                Side(
                    plane=side.plane,
                    points=side.points,
                    material=names.get(side.material, side.material),
                    mapping=side.mapping,
                    contents=side.contents,
                    flags=side.flags,
                    value=side.value,
                )
                for side in sides
            ]);
        }
        patches = [
            MapPatch(
                width=bent.width,
                height=bent.height,
                points=bent.points,
                material=names.get(bent.material, bent.material),
                places=bent.places,
            )
            for bent in item.patches
        ];
        made.append(MapItem(fields=dict(item.fields), brushes=brushes, patches=patches));
    }
    return made;
}
