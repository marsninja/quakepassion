impl held_name(data: bytes, at: int, size: int) -> str {
    end = at;
    while end < at + size and data[end] != 0 {
        end += 1;
    }
    return data[at:end].decode("utf-8", "replace");
}

impl wal_facts(data: bytes) -> WalFacts | None {
    if len(data) < 100 {
        return None;
    }
    found = WalFacts(name=held_name(data, 0, 32), next_name=held_name(data, 56, 32));
    found.width = int(struct.unpack("<I", data[32:36])[0]);
    found.height = int(struct.unpack("<I", data[36:40])[0]);
    found.flags = int(struct.unpack("<i", data[88:92])[0]);
    found.contents = int(struct.unpack("<i", data[92:96])[0]);
    found.value = int(struct.unpack("<i", data[96:100])[0]);
    if found.width < 1 or found.height < 1 or found.width > 4096 or found.height > 4096 {
        return None;
    }
    return found;
}

impl wal_with(data: bytes, flags: int, contents: int, value: int, next_name: str) -> bytes {
    if wal_facts(data) is None {
        return b"";
    }
    follows = next_name.encode("utf-8")[:31];
    out = bytearray(data);
    for index in range(32) {
        out[56 + index] = follows[index] if index < len(follows) else 0;
    }
    packed = struct.pack("<iii", flags, contents, value);
    for index in range(12) {
        out[88 + index] = packed[index];
    }
    return bytes(out);
}

impl flag_names(flags: int) -> list[str] {
    return [SURFACE_FLAGS[bit] for bit in range(len(SURFACE_FLAGS)) if flags & (1 << bit) != 0];
}

impl flag_named(flags: int, name: str, on: bool) -> int {
    for bit in range(len(SURFACE_FLAGS)) {
        if SURFACE_FLAGS[bit] == name.lower() {
            return (flags | (1 << bit)) if on else (flags & ~(1 << bit));
        }
    }
    return flags;
}

impl quake_frames(names: list[str], name: str) -> list[str] {
    tail = name.split("/")[-1];
    if len(tail) < 3 or tail[0] != "+" {
        return [name];
    }
    lead = name[:len(name) - len(tail)];
    row = "0123456789" if tail[1].isdigit() else "abcdefghij";
    if tail[1].lower() not in row {
        return [name];
    }
    found: list[str] = [];
    for mark in row {
        for other in names {
            if other.lower() == (lead + "+" + mark + tail[2:]).lower() {
                found.append(other);
            }
        }
    }
    return found if len(found) > 0 else [name];
}
