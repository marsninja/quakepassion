impl district_table -> DistrictTable {
    return DistrictTable(
        names=list(DISTRICT_NAMES),
        slots=[[list(spec) for spec in district] for district in DISTRICT_TEXTURES],
    );
}

impl material_word(spec: list[str]) -> str {
    if len(spec) < 3 {
        return "";
    }
    return spec[0] + ":" + (spec[1] + "/" if spec[0] == "q1" else "") + spec[2];
}

impl material_spec(word: str) -> list[str] | None {
    parts = word.split(":", 1);
    if len(parts) != 2 or parts[0] not in ["q1", "q2", "q3"] or not parts[1] {
        return None;
    }
    if parts[0] != "q1" {
        return [parts[0], "", parts[1]];
    }
    halves = parts[1].split("/", 1);
    if len(halves) != 2 or not halves[0] or not halves[1] {
        return None;
    }
    return ["q1", halves[0], halves[1]];
}

impl table_text(table: DistrictTable) -> str {
    lines = ["// The materials of each district's slots. A line: <district> <slot> <material>."];
    for (index, district) in enumerate(table.slots) {
        lines.append(
            "district "
                + str(index)
                + " "
                + (table.names[index] if index < len(table.names) else ""),
        );
        for (slot, spec) in enumerate(district) {
            if slot < len(SLOT_NAMES) {
                lines.append(str(index) + " " + SLOT_NAMES[slot] + " " + material_word(spec));
            }
        }
    }
    return "\n".join(lines) + "\n";
}

impl table_from(text: str, base: DistrictTable | None = None) -> DistrictTable {
    start = base if base is not None else district_table();
    made = DistrictTable(
        names=list(start.names),
        slots=[[list(spec) for spec in district] for district in start.slots],
    );
    for raw in text.split("\n") {
        words = raw.strip().split();
        if len(words) < 3 or words[0].startswith("//") {
            continue;
        }
        if words[0] == "district" {
            if words[1].isdigit() and int(words[1]) < len(made.names) {
                made.names[int(words[1])] = " ".join(words[2:]);
            }
            continue;
        }
        if not words[0].isdigit()
            or int(words[0]) >= len(made.slots)
            or words[1] not in SLOT_NAMES
        {
            continue;
        }
        spec = material_spec(words[2]);
        if spec is not None and SLOT_NAMES.index(words[1]) < len(made.slots[int(words[0])]) {
            made.slots[int(words[0])][SLOT_NAMES.index(words[1])] = spec;
        }
    }
    return made;
}

impl districts_path -> str {
    chosen = os.getenv("QP_DISTRICTS", "");
    if chosen {
        return chosen;
    }
    folder = os.getenv("QP_OVERRIDES", "");
    if not folder {
        configured = os.getenv("QP_CONFIG_DIR", "");
        folder = (configured or os.getenv("HOME", ".")) + "/.quakepassion-overrides";
    }
    return folder + "/passion/districts.txt";
}

impl kept_table -> DistrictTable {
    path = districts_path();
    if not os.path.isfile(path) {
        return district_table();
    }
    try {
        with open(path, "r") as file {
            return table_from(file.read());
        }
    } except OSError {
        return district_table();
    }
}

impl district_names -> list[str] {
    return kept_table().names;
}

impl material(zone: int, slot: int) -> int {
    return (zone % DISTRICTS) * SLOTS + slot;
}

impl expand(texture: Texture, palette: bytes, source: str) -> Texture {
    if len(palette) != 768 or len(texture.pixels) != texture.width * texture.height {
        raise ValueError("Invalid indexed material");
    }
    rgba = bytearray();
    for pixel in texture.pixels {
        index = int(pixel) * 3;
        rgba.extend([palette[index], palette[index + 1], palette[index + 2], u8(255)]);
    }
    return Texture(
        name=source + ":" + texture.name,
        width=texture.width,
        height=texture.height,
        rgba=bytes(rgba),
    );
}

impl lamp_textures -> list[Texture] {
    result: list[Texture] = [];
    for index in range(LAMP_COLORS) {
        rgb = LAMP_RGB[index];
        pixel = bytearray();
        pixel.extend([
            u8(int(rgb[0] * 255.0)),
            u8(int(rgb[1] * 255.0)),
            u8(int(rgb[2] * 255.0)),
            u8(255),
        ]);
        result.append(
            Texture(name="passion:lamp-" + str(index), width=1, height=1, rgba=bytes(pixel))
        );
    }
    return result;
}

impl Loader.q1(map_name: str, name: str) -> Texture {
    if not self.q1_palette {
        self.q1_palette = self.catalog.source("q1").read("gfx/palette.lmp");
    }
    if map_name not in self.q1_maps {
        self.q1_maps[map_name] = generated_miptex(
            parse_bsp(self.catalog.source("q1").read("maps/" + map_name + ".bsp")).textures,
            self.catalog.source("q1").paks,
        );
    }
    found = [texture for texture in self.q1_maps[map_name] if texture.name == name];
    if not found {
        raise ValueError("Missing Q1 material: " + name);
    }
    return expand(found[0], self.q1_palette, "q1");
}

impl Loader.q2(name: str) -> Texture {
    if not self.q2_palette {
        pcx = self.catalog.source("q2").read("pics/colormap.pcx");
        self.q2_palette = pcx[len(pcx) - 768:];
    }
    return expand(
        parse_wal(self.catalog.source("q2").read("textures/" + name + ".wal"), name),
        self.q2_palette,
        "q2",
    );
}

impl Loader.q3(name: str) -> Texture {
    texture = Texture(name=name);
    self.catalog.source("q3").pk3.texture(texture);
    if not texture.encoded {
        raise ValueError("Missing Q3 material: " + name);
    }
    texture.name = "q3:" + name;
    return texture;
}

impl Loader.load(spec: list[str]) -> Texture {
    if spec[0] == "q1" {
        return self.q1(spec[1], spec[2]);
    }
    if spec[0] == "q2" {
        return self.q2(spec[2]);
    }
    return self.q3(spec[2]);
}

impl editor_material_names(table: DistrictTable | None = None) -> dict[str, str] {
    chosen = table if table is not None else kept_table();
    names: dict[str, str] = {};
    for district in chosen.slots {
        for spec in district {
            if len(spec) >= 3 and spec[0] == "q1" {
                names["q1:" + spec[2]] = material_word(spec);
            }
        }
    }
    for spec in SPECIAL_TEXTURES {
        if len(spec) >= 3 and spec[0] == "q1" {
            names["q1:" + spec[2]] = material_word(spec);
        }
    }
    return names;
}

impl load_materials(directory: str, table: DistrictTable | None = None) -> list[Texture] {
    catalog = AssetCatalog(game="passion", directory=directory);
    result: list[Texture] = [];
    chosen = table if table is not None else kept_table();
    try {
        loader = Loader(catalog=catalog);
        for (index, district) in enumerate(DISTRICT_TEXTURES) {
            for (slot, spec) in enumerate(district) {
                wanted = chosen.slots[index][slot]
                    if index < len(chosen.slots) and slot < len(chosen.slots[index])
                    else spec;
                if wanted == spec {
                    result.append(loader.load(spec));
                    continue;
                }
                try {
                    result.append(loader.load(wanted));
                } except Exception {
                    result.append(loader.load(spec));
                }
            }
        }
        for spec in SPECIAL_TEXTURES {
            result.append(loader.load(spec));
        }
    } finally {
        catalog.close();
    }
    return result + lamp_textures();
}
