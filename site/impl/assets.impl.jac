impl assets_root -> str {
    return os.getenv("QP_ASSETS", "") or os.path.join(os.path.expanduser("~"), "quake-assets");
}

impl game_files(game: str) -> list[str] {
    found: list[str] = [];
    for folder in GAME_FOLDERS.get(game, []) {
        top = os.path.join(assets_root(), folder);
        if not os.path.isdir(top) {
            continue;
        }
        for name in sorted(os.listdir(top)) {
            if os.path.isfile(os.path.join(top, name)) {
                found.append(folder + "/" + name);
            }
        }
    }
    return found;
}

impl game_file(path: str) -> File {
    parts = path.split("/");
    held = len(parts) == 2
        and any([parts[0] in folders for folders in GAME_FOLDERS.values()])
        and parts[1] not in ["", ".", ".."];
    if not held {
        raise ValueError("No game file is named " + repr(path));
    }
    with open(os.path.join(assets_root(), parts[0], parts[1]), "rb") as kept {
        return File(kept.read(), "application/octet-stream");
    }
}
