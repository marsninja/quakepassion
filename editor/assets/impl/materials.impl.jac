impl ArchiveMaterials.reader -> Loader {
    loader = self.loader;
    if loader is None {
        catalog = AssetCatalog(game="passion", directory=self.directory);
        self.catalog = catalog;
        loader = Loader(catalog=catalog);
        self.loader = loader;
    }
    return loader;
}

impl ArchiveMaterials.archives -> AssetCatalog | None {
    self.reader();
    return self.catalog;
}

impl ArchiveMaterials.open_all {
    self.reader();
    catalog = self.catalog;
    if catalog is None {
        return;
    }
    for game in ["q1", "q2", "q3"] {
        try {
            catalog.source(game);
        } except Exception {
            continue;
        }
    }
}

impl ArchiveMaterials.texture(name: str) -> Texture {
    if name in self.found {
        return self.found[name];
    }
    image = self.fetch(name);
    if image is None {
        image = swatch_texture(name);
    }
    self.found[name] = image;
    return image;
}

impl ArchiveMaterials.files_folder -> str {
    if self.folder {
        return self.folder;
    }
    folder = os.getenv("QP_TEXTURES", "");
    return folder or os.getcwd() + "/textures";
}

impl ArchiveMaterials.file_names -> list[str] {
    return self.images_under(self.files_folder(), "file:");
}

impl ArchiveMaterials.extra_names(key: str) -> list[str] {
    if key not in self.extras {
        return [];
    }
    return self.images_under(self.extras[key], key + "/");
}

impl ArchiveMaterials.images_under(top: str, lead: str) -> list[str] {
    found: list[str] = [];
    if not os.path.isdir(top) {
        return found;
    }
    waiting: list[str] = [""];
    while len(waiting) > 0 {
        part = waiting.pop();
        folder = top + "/" + part if part else top;
        for entry_name in sorted(os.listdir(folder)) {
            inner = part + "/" + entry_name if part else entry_name;
            if os.path.isdir(folder + "/" + entry_name) {
                waiting.append(inner);
            } elif image_kind(entry_name) {
                found.append(lead + inner);
            }
        }
    }
    return sorted(found);
}

impl ArchiveMaterials.fetch(name: str) -> Texture | None {
    parts = name.split(":", 1);
    path = "";
    if len(parts) == 2 and parts[0] == "file" and parts[1] and ".." not in parts[1] {
        path = self.files_folder() + "/" + parts[1];
    } elif len(parts) == 2 and parts[0] in ["addon", "link"] and ".." not in parts[1] {
        halves = parts[1].split("/", 1);
        if len(halves) != 2 or parts[0] + ":" + halves[0] not in self.extras or not halves[1] {
            return None;
        }
        path = self.extras[parts[0] + ":" + halves[0]] + "/" + halves[1];
    }
    if path {
        kind = image_kind(path);
        if not kind or not os.path.isfile(path) {
            return None;
        }
        data = b"";
        try {
            with open(path, "rb") as handle {
                data = handle.read();
            }
        } except OSError {
            return None;
        }
        size = image_size(data, kind);
        if size[0] <= 0 or size[1] <= 0 {
            return None;
        }
        if kind == ".pcx" {
            try {
                read = parse_pcx(data, name);
                return Texture(name=name, width=read.width, height=read.height, rgba=read.pixels);
            } except Exception {
                return None;
            }
        }
        return Texture(name=name, width=size[0], height=size[1], encoded=data, extension=kind);
    }
    if len(parts) != 2 or parts[0] not in ["q1", "q2", "q3"] or not parts[1] {
        return None;
    }
    try {
        if parts[0] == "q1" {
            place = parts[1].split("/", 1);
            if len(place) != 2 {
                return None;
            }
            return self.reader().q1(place[0], place[1]);
        }
        if parts[0] == "q2" {
            return self.reader().q2(parts[1]);
        }
        image = self.reader().q3(parts[1]);
        size = image_size(image.encoded, image.extension);
        if size[0] > 0 and size[1] > 0 {
            image.width = size[0];
            image.height = size[1];
        }
        return image;
    } except Exception {
        if name not in self.missing {
            self.missing.append(name);
        }
        return None;
    }
}

impl ArchiveMaterials.has_game(game: str) -> bool {
    folder = "id1" if game == "q1" else ("baseq2" if game == "q2" else "baseq3");
    return os.path.isdir(self.directory + "/" + folder);
}

impl ArchiveMaterials.groups -> list[str] {
    if "" in self.listed {
        return self.listed[""];
    }
    result: list[str] = [];
    try {
        if self.has_game("q1") {
            maps: list[str] = [];
            for archive in self.reader().catalog.source("q1").paks {
                for name in archive.names() {
                    if name.startswith("maps/")
                        and name.endswith(".bsp")
                        and not name.startswith("maps/b_")
                    {
                        maps.append("q1:" + name[5:-4]);
                    }
                }
            }
            result.extend(sorted(maps));
        }
        if self.has_game("q2") {
            folders: list[str] = [];
            for archive in self.reader().catalog.source("q2").paks {
                for name in archive.names() {
                    parts = name.split("/");
                    if len(parts) == 3 and parts[0] == "textures" and name.endswith(".wal") {
                        group = "q2:" + parts[1];
                        if group not in folders {
                            folders.append(group);
                        }
                    }
                }
            }
            result.extend(sorted(folders));
        }
        if self.has_game("q3") {
            folders = [];
            for name in self.reader().catalog.source("q3").pk3.owners.keys() {
                parts = name.split("/");
                if len(parts) == 3
                    and parts[0] == "textures"
                    and (name.endswith(".jpg") or name.endswith(".tga"))
                {
                    group = "q3:" + parts[1];
                    if group not in folders {
                        folders.append(group);
                    }
                }
            }
            result.extend(sorted(folders));
        }
    } except Exception {
        result = [];
    }
    self.listed[""] = result;
    return result;
}

impl ArchiveMaterials.names(group: str) -> list[str] {
    if group in self.listed {
        return self.listed[group];
    }
    result: list[str] = [];
    parts = group.split(":", 1);
    if len(parts) == 2 and parts[0] in ["addon", "link"] {
        return self.extra_names(group);
    }
    try {
        if len(parts) == 2 and parts[0] == "q1" {
            data = self.reader().catalog.source("q1").read("maps/" + parts[1] + ".bsp");
            for image in parse_bsp(data).textures {
                if image.name and image.name != "missing" {
                    result.append("q1:" + parts[1] + "/" + image.name);
                }
            }
        } elif len(parts) == 2 and parts[0] == "q2" {
            prefix = "textures/" + parts[1] + "/";
            for archive in self.reader().catalog.source("q2").paks {
                for name in archive.names() {
                    if name.startswith(prefix) and name.endswith(".wal") {
                        result.append("q2:" + name[9:-4]);
                    }
                }
            }
        } elif len(parts) == 2 and parts[0] == "q3" {
            prefix = "textures/" + parts[1] + "/";
            for name in self.reader().catalog.source("q3").pk3.owners.keys() {
                if name.startswith(prefix) and (name.endswith(".jpg") or name.endswith(".tga")) {
                    result.append("q3:" + name[:-4]);
                }
            }
        }
    } except Exception {
        result = [];
    }
    result = sorted(result);
    self.listed[group] = result;
    return result;
}

impl ArchiveMaterials.close {
    catalog = self.catalog;
    if catalog is not None {
        catalog.close();
    }
    self.catalog = None;
    self.loader = None;
}

impl small_picture(image: Texture, limit: int = 72) -> Texture {
    longest = max(image.width, image.height);
    if longest <= limit or limit <= 0 or len(image.rgba) < image.width * image.height * 4 {
        return image;
    }
    width = max(1, image.width * limit // longest);
    height = max(1, image.height * limit // longest);
    pixels = bytearray(width * height * 4);
    for y in range(height) {
        row = (y * image.height // height) * image.width;
        for x in range(width) {
            source = (row + x * image.width // width) * 4;
            at = (y * width + x) * 4;
            pixels[at] = u8(image.rgba[source]);
            pixels[at + 1] = u8(image.rgba[source + 1]);
            pixels[at + 2] = u8(image.rgba[source + 2]);
            pixels[at + 3] = u8(255);
        }
    }
    return Texture(name=image.name, width=width, height=height, rgba=bytes(pixels));
}
