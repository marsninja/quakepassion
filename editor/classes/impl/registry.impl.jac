impl ClassInfo.field(key: str) -> FieldInfo | None {
    for known in self.fields {
        if known.name == key {
            return known;
        }
    }
    return None;
}

impl read_field(words: str) -> FieldInfo {
    parts = words.split(":");
    name = parts[0].strip();
    kind = FIELD_KINDS.get(parts[1].strip(), "text") if len(parts) > 1 else "text";
    preset = parts[2].strip() if len(parts) > 2 else "";
    rest = ":".join(parts[3:]).strip() if len(parts) > 3 else "";
    found = FieldInfo(name=name, kind=kind, preset=preset);
    if kind == "choice" {
        for pair in rest.split(";") {
            halves = pair.split("=", 1);
            if len(halves) == 2 {
                found.choices.append((halves[0].strip(), halves[1].strip()));
            }
        }
    } else {
        found.help = rest;
    }
    return found;
}

impl common_field(key: str) -> FieldInfo {
    for words in COMMON_FIELDS.split("|") {
        if words.startswith(key + ":") {
            return read_field(words);
        }
    }
    return FieldInfo(name=key);
}

impl read_class(line: str) -> ClassInfo | None {
    parts = [part.strip() for part in line.split("|")];
    if len(parts) < 4 or not parts[0] or " " in parts[0] {
        return None;
    }
    while len(parts) < 6 {
        parts.append("");
    }
    known = ClassInfo(name=parts[0], solid=parts[1] == "brush", games=parts[2], help=parts[3]);
    for words in parts[4].split(",") {
        if not words.strip() {
            continue;
        }
        read = read_field(words);
        if not read.help and read.kind != "choice" {
            read.help = common_field(read.name).help;
        }
        known.fields.append(read);
    }
    if parts[5] {
        known.flags = [name.strip() for name in parts[5].split(",")];
    }
    return known;
}

impl classes -> dict[str, ClassInfo] {
    if len(CLASS_CACHE) > 0 {
        return CLASS_CACHE;
    }
    for line in CLASS_TABLE {
        known = read_class(line);
        if known is not None {
            CLASS_CACHE[known.name] = known;
        }
    }
    return CLASS_CACHE;
}

impl add_classes(lines: list[str]) -> list[str] {
    table = classes();
    taken: list[str] = [];
    for line in lines {
        known = read_class(line);
        if known is None or (known.name in table and known.name not in ADDED_CLASSES) {
            continue;
        }
        table[known.name] = known;
        if known.name not in ADDED_CLASSES {
            ADDED_CLASSES.append(known.name);
        }
        taken.append(known.name);
    }
    return taken;
}

impl drop_classes(names: list[str]) {
    table = classes();
    for name in names {
        if name in ADDED_CLASSES {
            ADDED_CLASSES.remove(name);
            table.pop(name, None);
        }
    }
}

impl class_info(name: str) -> ClassInfo | None {
    return classes().get(name);
}

impl field_of(classname: str, key: str) -> FieldInfo {
    known = class_info(classname);
    if known is not None {
        if key == "spawnflags" and len(known.flags) > 0 {
            return FieldInfo(name=key, kind="flags", help="Its options");
        }
        said = known.field(key);
        if said is not None {
            return said;
        }
    }
    return common_field(key);
}

impl names_offered(kind: str, entities: list[dict[str, str]]) -> list[str] {
    wanted = "name" if kind == "link" else ("link" if kind == "name" else "");
    found: list[str] = [];
    if not wanted {
        return found;
    }
    for fields in entities {
        classname = fields.get("classname", "");
        for (key, value) in fields.items() {
            if value and value not in found and field_of(classname, key).kind == wanted {
                found.append(value);
            }
        }
    }
    return sorted(found);
}

impl class_names(game: str = "") -> list[str] {
    found: list[str] = [];
    for (name, known) in classes().items() {
        if not game or game == "passion" or game in known.games.split() {
            found.append(name);
        }
    }
    return sorted(found);
}

impl class_family(name: str) -> str {
    return name.split("_")[0] if "_" in name else name;
}

impl flag_set(value: str, bit: int) -> bool {
    try {
        return (int(float(value)) >> bit) & 1 == 1;
    } except ValueError {
        return False;
    }
}

impl flag_put(value: str, bit: int, on: bool) -> str {
    number = 0;
    try {
        number = int(float(value)) if value.strip() else 0;
    } except ValueError {
        number = 0;
    }
    if on {
        number = number | (1 << bit);
    } else {
        number = number & ~(1 << bit);
    }
    return str(number);
}
