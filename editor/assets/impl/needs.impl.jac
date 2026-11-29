impl sound_file(game: str, value: str) -> str {
    name = value.strip().replace("\\", "/");
    if not name or name.startswith("*") {
        return "";
    }
    if "." not in name.split("/")[-1] {
        name += ".wav";
    }
    if game == "q3" or name.lower().startswith("sound/") {
        return name;
    }
    return "sound/" + name;
}

impl model_file(value: str) -> str {
    name = value.strip().replace("\\", "/");
    if not name or name.startswith("*") or "." not in name.split("/")[-1] {
        return "";
    }
    return name;
}

impl needed_files(game: str, fields: dict[str, str]) -> list[tuple[str, str]] {
    found: list[tuple[str, str]] = [];
    for key in sorted(fields.keys()) {
        value = fields[key];
        if key in ["noise", "noise1", "noise2", "noise3", "noise4"] {
            wanted = sound_file(game, value);
            if wanted {
                found.append((key, wanted));
            }
        } elif key == "music" and game == "q3" {
            for part in value.split() {
                wanted = sound_file(game, part);
                if wanted {
                    found.append((key, wanted));
                }
            }
        } elif key in ["model", "model2"] {
            wanted = model_file(value);
            if wanted {
                found.append((key, wanted));
            }
        }
    }
    return found;
}

impl missing_files(needed: list[tuple[str, str]], held: set[str]) -> list[tuple[str, str]] {
    return [need for need in needed if need[1].lower() not in held];
}

impl held_names(names: list[str]) -> set[str] {
    return {name.lower() for name in names};
}

impl names_file(game: str, fields: dict[str, str], name: str) -> bool {
    wanted = name.strip().replace("\\", "/").lower();
    if not wanted {
        return False;
    }
    for (key, file) in needed_files(game, fields) {
        if file.lower() == wanted
            or fields.get(key, "").strip().replace("\\", "/").lower() == wanted
        {
            return True;
        }
    }
    return False;
}

impl file_field(key: str) -> str {
    if key in ["noise", "noise1", "noise2", "noise3", "noise4", "music"] {
        return "sound";
    }
    if key in ["model", "model2"] {
        return "model";
    }
    return "";
}

impl field_choices(game: str, kind: str, names: list[str]) -> list[str] {
    found: list[str] = [];
    for name in names {
        low = name.lower();
        if kind == "sound" and low.endswith(".wav") {
            if game == "q3" {
                found.append(name);
            } elif low.startswith("sound/") {
                found.append(name[6:]);
            }
        } elif kind == "model"
            and (
                low.endswith(".mdl")
                or low.endswith(".md2")
                or low.endswith(".md3")
                or low.endswith(".spr")
                or low.endswith(".sp2")
            )
        {
            found.append(name);
        }
    }
    return sorted(found);
}

impl material_spots(material: str) -> list[tuple[str, str]] {
    parts = material.split(":", 1);
    if len(parts) != 2 or not parts[1] or ".." in parts[1] {
        return [];
    }
    if parts[0] == "q2" {
        return [("q2", "textures/" + parts[1] + ".wal")];
    }
    if parts[0] == "q3" {
        return [("q3", parts[1] + ".tga"), ("q3", parts[1] + ".jpg")];
    }
    if parts[0] == "file" {
        return [("file", parts[1])];
    }
    return [];
}
