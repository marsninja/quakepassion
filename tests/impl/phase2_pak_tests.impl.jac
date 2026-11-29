impl build_pak(names: list[str], payloads: list[bytes]) -> bytes {
    body = b"";
    dir_entries = b"";
    offset = HEADER_SIZE;
    for i in range(len(names)) {
        name_bytes = names[i].encode("utf-8");
        padded = name_bytes + bytes([0] * (NAME_SIZE - len(name_bytes)));
        dir_entries += padded + struct.pack("<ii", offset, len(payloads[i]));
        body += payloads[i];
        offset += len(payloads[i]);
    }
    header = b"PACK" + struct.pack("<ii", offset, len(dir_entries));
    return header + body + dir_entries;
}
