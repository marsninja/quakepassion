impl collision_bsp(clip: bytes, head: int = 0, vis_offset: int = -1) -> bytes {
    lumps: list[bytes] = [];
    for i in range(15) {
        lumps.append(b"");
    }
    lumps[1] = struct.pack("<4fi", 0.0, 0.0, 1.0, 0.0, 2);
    lumps[2] = struct.pack("<i", 0);
    lumps[5] = struct.pack("<i2h6h2H", 0, -1, -1, 0, 0, 0, 0, 0, 0, 0, 0);
    lumps[9] = clip;
    lumps[10] = struct.pack("<ii6h2H4B", -2, vis_offset, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
    lumps[14] = struct.pack(
        "<9f7i", 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0, head, -1, -1, 0, 0, 0
    );
    header = struct.pack("<i", 29);
    payload = b"";
    for lump in lumps {
        header += struct.pack("<ii", 124 + len(payload), len(lump));
        payload += lump;
    }
    return header + payload;
}
