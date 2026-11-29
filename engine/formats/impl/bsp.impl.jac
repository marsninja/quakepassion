impl sniffed_extension(extension: str, data: bytes) -> str {
    if len(data) >= 4 and data[0] == 137 and data[1] == 80 and data[2] == 78 and data[3] == 71 {
        return ".png";
    }
    if len(data) >= 2 and data[0] == 255 and data[1] == 216 {
        return ".jpg";
    }
    lower = extension.lower();
    if lower == ".jpg" or lower == ".jpeg" {
        return ".tga";
    }
    return extension;
}

impl mover_origin(fields: dict[str, str]) -> Vec3 {
    parts = fields.get("origin", "0 0 0").split();
    if len(parts) != 3 {
        raise ValueError("Invalid mover origin");
    }
    return Vec3(x=float(parts[0]), y=float(parts[1]), z=float(parts[2]));
}

impl model_bounds(bsp: Bsp, model: int, origin: Vec3 | None = None) -> AABB {
    record = bsp.models[model];
    spread = Vec3(x=1.0, y=1.0, z=1.0);
    placed = origin if origin is not None else Vec3();
    return AABB(mins=record.mins.sub(spread).add(placed), maxs=record.maxs.add(spread).add(placed));
}

impl require_range(data: bytes, offset: int, size: int) {
    if offset < 0 or size < 0 or offset > len(data) or size > len(data) - offset {
        raise ValueError("BSP byte range outside its lump");
    }
}

impl i32_at(data: bytes, p: int) -> int {
    require_range(data, p, 4);
    return int(struct.unpack("<i", data[p:p + 4])[0]);
}

impl u16_at(data: bytes, p: int) -> int {
    require_range(data, p, 2);
    return int(struct.unpack("<H", data[p:p + 2])[0]);
}

impl s16_at(data: bytes, p: int) -> int {
    require_range(data, p, 2);
    return int(struct.unpack("<h", data[p:p + 2])[0]);
}

impl f32_at(data: bytes, p: int) -> float {
    require_range(data, p, 4);
    v = float(struct.unpack("<f", data[p:p + 4])[0]);
    if not math.isfinite(v) {
        raise ValueError("Non-finite BSP coordinate");
    }
    return v;
}

impl vec_at(data: bytes, p: int) -> Vec3 {
    return Vec3(x=f32_at(data, p), y=f32_at(data, p + 4), z=f32_at(data, p + 8));
}

impl bounds_at(data: bytes, p: int) -> Vec3 {
    return Vec3(
        x=float(s16_at(data, p)), y=float(s16_at(data, p + 2)), z=float(s16_at(data, p + 4))
    );
}

impl records(data: bytes, size: int) -> int {
    if len(data) % size != 0 {
        raise ValueError("Partial BSP record");
    }
    return len(data) // size;
}

impl check_index(index: int, count: int) {
    if index < 0 or index >= count {
        raise ValueError("Invalid BSP table index");
    }
}

impl entity_text(entities: list[MapEntity]) -> str {
    lines: list[str] = [];
    for entity in entities {
        lines.append("{");
        for (key, value) in entity.fields.items() {
            lines.append("\"" + key.replace("\"", "") + "\" \"" + value.replace("\"", "") + "\"");
        }
        lines.append("}");
    }
    return "\n".join(lines) + "\n";
}

impl parse_entities(text: str) -> list[MapEntity] {
    result: list[MapEntity] = [];
    current = MapEntity();
    opened = False;
    key = "";
    have_key = False;
    i = 0;
    while i < len(text) {
        c = text[i];
        if c == "\x00" {
            break;
        }
        if c == " " or c == "\n" or c == "\r" or c == "\t" {
            i += 1;
            continue;
        }
        if c == "/" and i + 1 < len(text) and text[i + 1] == "/" {
            while i < len(text) and text[i] != "\n" {
                i += 1;
            }
            continue;
        }
        if c == "{" {
            if opened {
                raise ValueError("Nested BSP entity");
            }
            current = MapEntity();
            opened = True;
            i += 1;
            continue;
        }
        if c == "}" {
            if not opened or have_key {
                raise ValueError("Incomplete BSP entity");
            }
            result.append(current);
            opened = False;
            i += 1;
            continue;
        }
        if c != "\"" or not opened {
            raise ValueError("Expected quoted BSP entity field");
        }
        i += 1;
        value = "";
        while i < len(text) and text[i] != "\"" {
            value += text[i];
            i += 1;
        }
        if i >= len(text) {
            raise ValueError("Unterminated BSP entity string");
        }
        i += 1;
        if have_key {
            if key == "message" {
                value = value.replace("\\n", "\n");
            }
            current.fields[key] = value;
            have_key = False;
        } else {
            key = value;
            have_key = True;
        }
    }
    if opened {
        raise ValueError("Unterminated BSP entity");
    }
    return result;
}

impl decode_pvs(data: bytes, offset: int, leaf_count: int) -> list[int] {
    result: list[int] = [];
    if offset == -1 {
        for i in range(1, leaf_count) {
            result.append(i);
        }
        return result;
    }
    p = offset;
    leaf = 1;
    while leaf < leaf_count {
        require_range(data, p, 1);
        bits = int(data[p]);
        p += 1;
        if bits == 0 {
            require_range(data, p, 1);
            run = int(data[p]);
            p += 1;
            if run == 0 {
                raise ValueError("Zero-length BSP visibility run");
            }
            leaf += run * 8;
        } else {
            for bit in range(8) {
                if leaf < leaf_count and bits & (1 << bit) != 0 {
                    result.append(leaf);
                }
                leaf += 1;
            }
        }
    }
    return result;
}

impl brush_climbable(contents: int, game: str) -> bool {
    return game == "q2" and contents & 0x20000000 != 0;
}

impl brush_current_bits(contents: int, game: str) -> int {
    return contents & 0xFC0000 if game == "q2" else 0;
}

impl current_flow(bits: int) -> Vec3 | None {
    if bits & 0xFC0000 == 0 {
        return None;
    }
    direction = Vec3();
    if bits & 0x40000 {
        direction.x += 1.0;
    }
    if bits & 0x80000 {
        direction.y += 1.0;
    }
    if bits & 0x100000 {
        direction.x -= 1.0;
    }
    if bits & 0x200000 {
        direction.y -= 1.0;
    }
    if bits & 0x400000 {
        direction.z += 1.0;
    }
    if bits & 0x800000 {
        direction.z -= 1.0;
    }
    return direction;
}
