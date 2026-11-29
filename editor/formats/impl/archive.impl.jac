impl write_pak(files: list[tuple[str, bytes]]) -> bytes {
    body = bytearray();
    directory = bytearray();
    offset = 12;
    for (name, data) in files {
        raw = name.encode("utf-8");
        if len(raw) > 55 {
            raise ValueError("A PAK name is at most 55 bytes: " + name);
        }
        body.extend(data);
        directory.extend(raw);
        directory.extend(bytes(56 - len(raw)));
        directory.extend(struct.pack("<ii", offset, len(data)));
        offset += len(data);
    }
    head = bytearray(b"PACK");
    head.extend(struct.pack("<ii", offset, len(directory)));
    head.extend(body);
    head.extend(directory);
    return bytes(head);
}

impl crc_table -> list[int] {
    table: list[int] = [];
    for n in range(256) {
        c = n;
        for k in range(8) {
            if c & 1 {
                c = 0xEDB88320 ^ (c >> 1);
            } else {
                c = c >> 1;
            }
        }
        table.append(c);
    }
    return table;
}

impl crc32_of(data: bytes) -> int {
    table = crc_table();
    c = 0xFFFFFFFF;
    for value in data {
        c = table[(c ^ value) & 0xFF] ^ (c >> 8);
    }
    return (c ^ 0xFFFFFFFF) & 0xFFFFFFFF;
}

impl write_zip(files: list[tuple[str, bytes]]) -> bytes {
    body = bytearray();
    central = bytearray();
    for (name, data) in files {
        raw = name.encode("utf-8");
        check = crc32_of(data);
        offset = len(body);
        body.extend(b"PK\x03\x04");
        body.extend(struct.pack("<HHHHH", 20, 0, 0, 0, 33));
        body.extend(struct.pack("<I", check));
        body.extend(struct.pack("<II", len(data), len(data)));
        body.extend(struct.pack("<HH", len(raw), 0));
        body.extend(raw);
        body.extend(data);
        central.extend(b"PK\x01\x02");
        central.extend(struct.pack("<HHHHHH", 20, 20, 0, 0, 0, 33));
        central.extend(struct.pack("<I", check));
        central.extend(struct.pack("<II", len(data), len(data)));
        central.extend(struct.pack("<HHHHH", len(raw), 0, 0, 0, 0));
        central.extend(struct.pack("<II", 0, offset));
        central.extend(raw);
    }
    count = len(files);
    tail = bytearray(b"PK\x05\x06");
    tail.extend(struct.pack("<HHHH", 0, 0, count, count));
    tail.extend(struct.pack("<II", len(central), len(body)));
    tail.extend(struct.pack("<H", 0));
    body.extend(central);
    body.extend(tail);
    return bytes(body);
}

impl folder_children(names: list[str], folder: str) -> tuple[list[str], list[str]] {
    lead = folder + "/" if folder else "";
    folders: list[str] = [];
    files: list[str] = [];
    for name in names {
        if not name.startswith(lead) or len(name) == len(lead) {
            continue;
        }
        rest = name[len(lead):];
        cut = rest.find("/");
        if cut < 0 {
            files.append(rest);
        } elif rest[:cut] not in folders {
            folders.append(rest[:cut]);
        }
    }
    return (sorted(folders), sorted(files));
}

impl file_kind(name: str) -> str {
    low = name.lower();
    dot = low.rfind(".");
    ending = low[dot + 1:] if dot >= 0 else "";
    if ending in ["wal", "tga", "jpg", "jpeg", "pcx", "png", "lmp"] {
        return "image";
    }
    if ending in [
        "cfg",
        "txt",
        "shader",
        "arena",
        "bot",
        "skin",
        "menu",
        "rc",
        "lst",
        "def",
        "c",
        "h",
        "map",
        "ent",
        "script",
        "str",
    ]
    {
        return "text";
    }
    if ending in ["wav"] {
        return "sound";
    }
    if ending in ["mdl", "md2", "md3", "spr", "sp2"] {
        return "model";
    }
    if ending in ["bsp", "aas"] {
        return "map";
    }
    return "other";
}

impl pak_files(data: bytes) -> list[tuple[str, bytes]] {
    archive = parse_pak(data);
    found: list[tuple[str, bytes]] = [];
    for record in archive.entries {
        found.append((record.name, archive.data[record.offset:record.offset + record.size]));
    }
    return found;
}

impl zip_files(path: str) -> list[tuple[str, bytes]] {
    found: list[tuple[str, bytes]] = [];
    archive = ZipFile(path);
    for name in archive.namelist() {
        if not name.endswith("/") {
            found.append((name, archive.read(name)));
        }
    }
    archive.close();
    return found;
}

impl packed_name(name: str) -> str {
    return name.replace("\\", "/").strip("/").lower();
}

impl files_with(files: list[tuple[str, bytes]], name: str, data: bytes) -> list[tuple[str, bytes]] {
    wanted = packed_name(name);
    made: list[tuple[str, bytes]] = [];
    placed = False;
    for (held, contents) in files {
        if packed_name(held) == wanted {
            made.append((held, data));
            placed = True;
        } else {
            made.append((held, contents));
        }
    }
    if not placed {
        made.append((name.replace("\\", "/").strip("/"), data));
    }
    return made;
}

impl files_without(files: list[tuple[str, bytes]], name: str) -> list[tuple[str, bytes]] {
    wanted = packed_name(name);
    folder = name.replace("\\", "/").endswith("/");
    made: list[tuple[str, bytes]] = [];
    for (held, contents) in files {
        low = packed_name(held);
        if low == wanted or (folder and low.startswith(wanted + "/")) {
            continue;
        }
        made.append((held, contents));
    }
    return made;
}

impl wad_member(name: str) -> tuple[str, str] | None {
    cut = name.lower().find(".wad/");
    if cut < 0 or cut + 5 >= len(name) {
        return None;
    }
    return (name[:cut + 4], name[cut + 5:]);
}

impl wad_names(wad: str, data: bytes) -> list[str] {
    try {
        return [wad + "/" + lump.name for lump in wad_lumps(data) if lump.name];
    } except ValueError {
        return [];
    }
}

impl wad_lump(data: bytes, name: str) -> tuple[bytes, int] | None {
    try {
        for lump in wad_lumps(data) {
            if lump.name == name.lower() {
                return (data[lump.offset:lump.offset + lump.size], lump.kind);
            }
        }
    } except ValueError {
        return None;
    }
    return None;
}

impl lies_in(path: str, folders: list[str]) -> bool {
    home = os.path.dirname(os.path.realpath(path));
    for folder in folders {
        if folder and os.path.realpath(folder) == home {
            return True;
        }
    }
    return False;
}
