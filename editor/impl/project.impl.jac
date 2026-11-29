impl manifest_words(line: str) -> list[str] {
    words: list[str] = [];
    word = "";
    quoted = False;
    began = False;
    for letter in line {
        if letter == "\"" {
            quoted = not quoted;
            began = True;
        } elif letter in " \t" and not quoted {
            if began {
                words.append(word);
            }
            word = "";
            began = False;
        } else {
            word += letter;
            began = True;
        }
    }
    if began {
        words.append(word);
    }
    return words;
}

impl manifest_word(word: str) -> str {
    plain = word.replace("\"", "'");
    return "\"" + plain + "\"" if " " in plain or ";" in plain or not plain else plain;
}

impl file_name(words: str) -> str {
    return "".join([
        letter
        for letter in words.strip().replace(" ", "_")
        if letter.isalnum() or letter in "_-"
    ]);
}

impl read_project(text: str) -> Project {
    found = Project();
    for raw in text.split("\n") {
        line = raw.strip();
        if not line or line.startswith("//") {
            continue;
        }
        words = manifest_words(line);
        key = words[0];
        value = words[1] if len(words) > 1 else "";
        if key == "name" {
            found.name = " ".join(words[1:]);
        } elif key == "game" and value in ["passion", "q1", "q2", "q3"] {
            found.game = value;
        } elif key == "start" {
            found.start = file_name(value);
        } elif key == "material" {
            found.material = value;
        } elif key == "build" and value in ["full", "quick", "flat"] {
            found.build = value;
        } elif key == "bake" and value.isdigit() {
            found.bake = int(value);
        } elif key == "bake" and value == "planes" {
            found.bake = 1;
        } elif key == "scene" and file_name(value) {
            if file_name(value) not in found.scenes {
                found.scenes.append(file_name(value));
            }
        } elif key == "addon" and value and ".." not in value {
            if value not in found.addons {
                found.addons.append(value);
            }
        } elif key == "recipe" and len(words) > 2 and file_name(value) {
            found.recipes[file_name(value)] = " ".join(words[2:]);
        } elif key == "link" and len(words) > 2 and file_name(value) {
            found.links[file_name(value).lower()] = words[2];
        } elif key == "list" and file_name(value) {
            found.lists[file_name(value).lower()] = words[2:];
        } else {
            found.other.append(line);
        }
    }
    return found;
}

impl write_project(project: Project) -> str {
    lines = [
        "// A QuakePassion project.",
        "name " + manifest_word(project.name),
        "game " + project.game,
    ];
    if project.start {
        lines.append("start " + project.start);
    }
    if project.material {
        lines.append("material " + manifest_word(project.material));
    }
    if project.build {
        lines.append("build " + project.build);
    }
    if project.bake > 0 {
        lines.append("bake " + ("planes" if project.bake == 1 else str(project.bake)));
    }
    for scene_name in sorted(project.scenes) {
        lines.append("scene " + scene_name);
    }
    for addon in sorted(project.addons) {
        lines.append("addon " + manifest_word(addon));
    }
    for recipe in sorted(project.recipes.keys()) {
        lines.append("recipe " + recipe + " " + manifest_word(project.recipes[recipe]));
    }
    for link in sorted(project.links.keys()) {
        lines.append("link " + link + " " + manifest_word(project.links[link]));
    }
    for kept in sorted(project.lists.keys()) {
        lines.append(
            "list "
                + kept
                + "".join([" " + manifest_word(material) for material in project.lists[kept]]),
        );
    }
    for line in project.other {
        lines.append(line);
    }
    return "\n".join(lines) + "\n";
}

impl addon_classes(text: str) -> list[str] {
    found: list[str] = [];
    for raw in text.split("\n") {
        line = raw.strip();
        if line.startswith("class ") and len(line[6:].split("|")) >= 4 {
            found.append(line[6:].strip());
        }
    }
    return found;
}

impl addon_folders(text: str) -> dict[str, str] {
    found: dict[str, str] = {};
    for raw in text.split("\n") {
        words = raw.strip().split(None, 1);
        if len(words) == 2 and words[0] in ["textures", "prefabs"] {
            folder = words[1].strip().strip("\"").replace("\\", "/").rstrip("/");
            if folder and not folder.startswith("/") and ".." not in folder.split("/") {
                found[words[0]] = folder;
            }
        }
    }
    return found;
}

impl addon_label(path: str) -> str {
    base = path.replace("\\", "/").split("/")[-1];
    cut = base.rfind(".");
    if cut > 0 {
        base = base[:cut];
    }
    said = "";
    for letter in base.lower() {
        said += letter if letter.isalnum() or letter == "_" else "_";
    }
    return said or "addon";
}
