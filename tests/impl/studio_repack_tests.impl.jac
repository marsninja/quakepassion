impl wad_of(lumps: list[tuple[str, int, bytes]]) -> bytes {
    body = bytearray();
    table = bytearray();
    for (name, kind, data) in lumps {
        table.extend(struct.pack("<iii", 12 + len(body), len(data), len(data)));
        table.extend(bytes([kind, 0, 0, 0]));
        raw = name.encode("utf-8")[:15];
        table.extend(raw + bytes(16 - len(raw)));
        body.extend(data);
    }
    head = bytearray(b"WAD2");
    head.extend(struct.pack("<ii", len(lumps), 12 + len(body)));
    return bytes(head) + bytes(body) + bytes(table);
}
