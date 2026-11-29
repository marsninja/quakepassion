impl Layers.climb with ContentPack entry {
    self.packs.insert(0, here);
    visit [here ->:Over:->];
}

impl FindPack.start with Shelf entry {
    visit [here ->:Stocks:->];
}

impl FindPack.check with ContentPack entry {
    if here.id == self.id {
        self.found = here;
        disengage;
    }
}

impl GamePacks.start with Shelf entry {
    visit [here ->:Stocks:->];
}

impl GamePacks.check with ContentPack entry {
    if here.game == self.game {
        self.packs.append(here);
    }
}

impl Shelf.stock(id: str, game: str, title: str, folder: str, base: str = "") -> ContentPack {
    pack = ContentPack(id=id, game=game, title=title, folder=folder, order=self.stocked);
    self.stocked += 1;
    self +>:Stocks:+> pack;
    if base {
        beneath = self.find(base);
        if beneath is not None {
            pack +>:Over:+> beneath;
        }
    }
    return pack;
}

impl Shelf.find(id: str) -> ContentPack | None {
    search = self spawn FindPack(id=id);
    return search.found;
}

impl Shelf.packs(game: str) -> list[ContentPack] {
    listed = self spawn GamePacks(game=game);
    ordered: list[ContentPack] = [];
    for pack in listed.packs {
        at = len(ordered);
        while at > 0 and ordered[at - 1].order > pack.order {
            at -= 1;
        }
        ordered.insert(at, pack);
    }
    return ordered;
}

impl shelf -> Shelf {
    known = _content.shelf;
    if known is not None {
        return known;
    }
    made = Shelf();
    made.stock("q1", "q1", "Quake", "id1");
    made.stock("hipnotic", "q1", "Scourge of Armagon", "quake/hipnotic", "q1");
    made.stock("rogue", "q1", "Dissolution of Eternity", "quake/rogue", "q1");
    made.stock("q1r", "q1", "Quake (2021 re-release)", "quake/rerelease/id1", "q1");
    made.stock("dopa", "q1", "Dimension of the Past", "quake/rerelease/dopa", "q1r");
    made.stock("mg1", "q1", "Dimension of the Machine", "quake/rerelease/mg1", "q1r");
    made.stock("mg3", "q1", "The Thirtieth Passing (mg3)", "quake/rerelease/mg3", "q1r");
    made.stock("q1ctf", "q1", "Threewave CTF", "quake/rerelease/ctf", "q1r");
    made.stock("q2", "q2", "Quake II", "baseq2");
    made.stock("xatrix", "q2", "The Reckoning", "quake2/xatrix", "q2");
    made.stock("groundzero", "q2", "Ground Zero", "quake2/rogue", "q2");
    made.stock("q2ctf", "q2", "Capture the Flag", "quake2/ctf", "q2");
    made.stock("q3", "q3", "Quake III Arena", "baseq3");
    made.stock("teamarena", "q3", "Team Arena", "quake3/missionpack", "q3");
    _content.shelf = made;
    return made;
}

impl folders_path -> str {
    configured = os.getenv("QP_CONFIG_DIR", "");
    return (configured or os.path.expanduser("~")) + "/.quakepassion-folders.txt";
}

impl read_folders(text: str) -> dict[str, str] {
    found: dict[str, str] = {};
    for raw in text.replace("\r", "").split("\n") {
        line = raw.strip();
        cut = line.find(" ");
        if line.startswith("#") or cut <= 0 {
            continue;
        }
        folder = line[cut + 1:].strip();
        if folder {
            found[line[:cut]] = folder;
        }
    }
    return found;
}

impl folders_text(folders: dict[str, str]) -> str {
    lines = ["# QuakePassion: where each game's files are (ed_game <game> dir <folder>)"];
    for id in sorted(folders.keys()) {
        lines.append(id + " " + folders[id]);
    }
    return "\n".join(lines) + "\n";
}

impl set_folders -> dict[str, str] {
    if not _content.folders_read {
        _content.folders_read = True;
        try {
            with open(folders_path(), "r") as file {
                _content.folders = read_folders(file.read());
            }
        } except OSError {
            _content.folders = {};
        }
    }
    return _content.folders;
}

impl keep_folder(id: str, folder: str) -> bool {
    folders = set_folders();
    if folder {
        folders[id] = folder;
    } else {
        folders.pop(id, None);
    }
    try {
        with open(folders_path(), "w") as file {
            file.write(folders_text(folders));
        }
    } except OSError {
        return False;
    }
    return True;
}

impl assets_root -> str {
    configured = os.getenv("QP_ASSETS", "");
    if configured == "" {
        chosen = set_folders().get("root", "");
        return chosen or os.path.expanduser("~") + "/quake-assets";
    }
    if os.getenv("QP_GAME", "q1") == "passion" {
        return configured;
    }
    trimmed = configured.replace("\\", "/").rstrip("/");
    cut = trimmed.rfind("/");
    return trimmed[:cut] if cut > 0 else ".";
}

impl pack_folder(pack: ContentPack) -> str {
    configured = os.getenv("QP_ASSETS", "");
    if configured != "" and pack.id == os.getenv("QP_GAME", "q1") {
        return configured;
    }
    chosen = set_folders().get(pack.id, "");
    if chosen {
        return chosen;
    }
    return assets_root() + "/" + pack.folder;
}

impl installed(pack: ContentPack) -> bool {
    return os.path.isdir(pack_folder(pack));
}

impl pack_path(pack: ContentPack) -> str {
    layers = pack spawn Layers();
    return PATH_SEPARATOR.join([pack_folder(layer) for layer in layers.packs]);
}

impl game_packs(game: str) -> list[ContentPack] {
    return [pack for pack in shelf().packs(game) if installed(pack)];
}

impl playing(game: str) -> ContentPack | None {
    stocked = shelf();
    chosen = stocked.find(_content.playing.get(game, game));
    return chosen if chosen is not None else stocked.find(game);
}

impl play_pack(id: str) -> str {
    pack = shelf().find(id);
    if pack is None {
        return "";
    }
    _content.playing[pack.game] = pack.id;
    return pack.game;
}

impl pack_start_map(id: str) -> str {
    starts = {
        "xatrix": "xswamp",
        "groundzero": "rmine1",
        "q2ctf": "q2ctf1",
        "teamarena": "mpteam1",
        "q1ctf": "ctf1",
        "q2": "base1",
        "q3": "q3dm1",
        "q1": "e1m1",
    };
    return starts.get(id, "start");
}

impl game_directory(game: str) -> str {
    if game == "passion" {
        return assets_root();
    }
    pack = playing(game);
    if pack is None {
        return assets_root() + "/" + game;
    }
    return with_generated(pack_path(pack), pack.id);
}

impl search_folders(path: str) -> list[str] {
    return [folder for folder in path.split(PATH_SEPARATOR) if folder != ""];
}

impl archive_paths(path: str, extension: str) -> list[str] {
    found: list[str] = [];
    for folder in search_folders(path) {
        if not os.path.isdir(folder) {
            continue;
        }
        for filename in sorted(os.listdir(folder)) {
            if filename.lower().endswith(extension) {
                found.append(folder + "/" + filename);
            }
        }
    }
    return found;
}

impl loose_file(path: str, name: str) -> str {
    if not path or not name or name.startswith("/") or ".." in name {
        return "";
    }
    folders = search_folders(path);
    for i in range(len(folders)) {
        candidate = folders[len(folders) - 1 - i] + "/" + name.replace("\\", "/");
        if os.path.exists(candidate) {
            return candidate;
        }
    }
    return "";
}
