impl material_of(name: str) -> str {
    return name[7:] if name.startswith("studio:") else name;
}

impl sky_material(name: str, catalog: AssetCatalog) -> bool {
    parts = name.split(":", 1);
    if len(parts) != 2 {
        return False;
    }
    last = parts[1].split("/")[-1].lower();
    if parts[0] == "q1" {
        return last.startswith("sky");
    }
    if parts[0] == "q2" {
        return "sky" in last;
    }
    return parts[0] == "q3" and catalog.source("q3").pk3.is_sky(parts[1]);
}

impl chosen_material(
    level: Level, surfaces: list[int], fields: dict[str, str], catalog: AssetCatalog
) -> str {
    said = fields.get("_sky", "");
    if said and sky_material(said, catalog) {
        return said;
    }
    counts: dict[int, int] = {};
    for face in level.bsp.faces {
        if face.texture in surfaces {
            counts[face.texture] = counts.get(face.texture, 0) + 1;
        }
    }
    best = surfaces[0];
    for t in surfaces {
        if counts.get(t, 0) > counts.get(best, 0) {
            best = t;
        }
    }
    return material_of(level.bsp.textures[best].name);
}

impl quake_layers(level: Level, surfaces: list[int], material: str) -> int {
    wanted = "q1:" + material.split("/")[-1].split(":")[-1];
    found = -1;
    for t in surfaces {
        texture = level.bsp.textures[t];
        if not texture.name.startswith("q1:")
            or not texture.rgba
            or texture.width != texture.height * 2
        {
            continue;
        }
        if texture.name == wanted {
            return t;
        }
        if found < 0 {
            found = t;
        }
    }
    return found;
}

impl box_fields(fields: dict[str, str], catalog: AssetCatalog) -> dict[str, str] {
    source = fields.get("_sky_source", "");
    if fields.get("sky", "") or not source {
        return fields;
    }
    try {
        return worldspawn_fields(catalog.source("q2").read("maps/" + source + ".bsp"));
    } except Exception {
        return fields;
    }
}

impl raise_sky(level: Level, catalog: AssetCatalog) {
    surfaces = [
        t
        for t in range(len(level.bsp.textures))
        if sky_material(material_of(level.bsp.textures[t].name), catalog)
    ];
    if not surfaces {
        return;
    }
    fields: dict[str, str] = {};
    for entity in level.bsp.entities + level.source_entities {
        if entity.fields.get("classname", "") == "worldspawn" {
            fields = entity.fields;
            break;
        }
    }
    material = chosen_material(level, surfaces, fields, catalog);
    box: list[Texture] = [];
    game = material.split(":")[0];
    if game == "q1" {
        layers = quake_layers(level, surfaces, material);
        if layers < 0 {
            return;
        }
        level.sky_layer_texture = layers;
    } elif game == "q2" {
        original = box_fields(fields, catalog);
        library = catalog.source("q2");
        name = original.get("sky", "") or "unit1_";
        for suffix in ["rt", "lf", "bk", "ft", "up", "dn"] {
            path = "env/" + name + suffix + ".tga";
            box.append(Texture(name=path, encoded=library.read(path), extension=".tga"));
        }
        level.sky_rotate = atof(original.get("skyrotate", "0") or "0");
        axis = original.get("skyaxis", "").split();
        if len(axis) == 3 {
            level.sky_axis = Vec3(x=atof(axis[0]), y=atof(axis[1]), z=atof(axis[2]));
        }
    } else {
        parts = catalog.source("q3").pk3.sky_parts(material.split(":", 1)[1]);
        box = parts.farbox;
        level.sky_clouds = parts.clouds;
        level.cloud_height = parts.cloud_height;
    }
    level.bsp.sky = box;
    level.sky_textures = surfaces;
}
