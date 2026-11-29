impl q2_leaf_model(head: int) -> bytes {
    lumps: list[bytes] = [];
    for i in range(19) {
        lumps.append(b"");
    }
    lumps[0] = b'{"classname" "worldspawn"}\x00';
    lumps[1] = struct.pack("<ffffi", 1.0, 0.0, 0.0, 0.0, 0);
    lumps[4] = struct.pack("<iii", 0, -1, -1) + bytes(16);
    lumps[8] = struct.pack("<ihh", 1, -1, 0) + bytes(20);
    lumps[13] = bytes(36)
        + struct.pack("<iii", 0, 0, 0)
        + bytes(36)
        + struct.pack("<iii", head, 0, 0);
    directory = b"IBSP" + struct.pack("<i", 38);
    payload = b"";
    offset = 160;
    for lump in lumps {
        directory += struct.pack("<ii", offset, len(lump));
        payload += lump;
        offset += len(lump);
    }
    return directory + payload;
}
