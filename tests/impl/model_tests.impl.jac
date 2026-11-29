impl md2_fixture -> bytes {
    header = b"IDP2"
        + struct.pack("<16i", 8, 8, 8, 52, 1, 3, 3, 1, 0, 2, 68, 132, 144, 156, 260, 260);
    skin = b"skin.pcx" + bytes(56);
    coords = struct.pack("<6h", 0, 0, 7, 0, 0, 7);
    triangle = struct.pack("<6H", 0, 1, 2, 2, 0, 1);
    points = bytes([0, 0, 0, 0, 2, 0, 0, 0, 0, 2, 0, 0]);
    first = struct.pack("<6f", 1.0, 1.0, 1.0, 0.0, 0.0, 0.0) + b"first" + bytes(11) + points;
    second = struct.pack("<6f", 2.0, 2.0, 2.0, 10.0, 0.0, 0.0) + b"second" + bytes(10) + points;
    return header + skin + coords + triangle + first + second;
}

impl pcx_fixture(encoded: bytes) -> bytes {
    header = bytes([10, 5, 1, 8])
        + struct.pack("<4H", 0, 0, 2, 1)
        + bytes(53)
        + bytes([1])
        + struct.pack("<H", 4)
        + bytes(60);
    palette: list[int] = [];
    for i in range(256) {
        palette.extend([i, i, i]);
    }
    return header + encoded + bytes([12]) + bytes(palette);
}

impl mdl_fixture -> bytes {
    header = b"IDPO"
        + struct.pack(
            "<i10f8if",
            6,
            1.0,
            1.0,
            1.0,
            0.0,
            0.0,
            0.0,
            1.0,
            0.0,
            0.0,
            0.0,
            1,
            2,
            2,
            3,
            1,
            1,
            0,
            0,
            1.0,
        );
    skins = struct.pack("<2i2f", 1, 2, 0.1, 0.2) + bytes([0, 1, 2, 3, 3, 2, 1, 0]);
    coords = struct.pack("<9i", 32, 0, 0, 0, 1, 0, 0, 0, 1);
    triangle = struct.pack("<4i", 0, 0, 1, 2);
    group = struct.pack("<2i", 1, 2) + bytes(8) + struct.pack("<2f", 0.1, 0.2);
    first = bytes(8) + b"idle" + bytes(12) + bytes([0, 0, 0, 0, 2, 0, 0, 0, 0, 2, 0, 0]);
    second = bytes(8) + b"move" + bytes(12) + bytes([0, 0, 0, 0, 4, 0, 0, 0, 0, 4, 0, 0]);
    return header + skins + coords + triangle + group + first + second;
}

impl md3_fixture -> bytes {
    header = b"IDP3"
        + struct.pack("<i", 15)
        + bytes(64)
        + struct.pack("<9i", 0, 1, 1, 1, 0, 108, 164, 276, 512);
    frame = bytes(40) + b"idle" + bytes(12);
    tag = b"tag_weapon"
        + bytes(54)
        + struct.pack("<12f", 1.0, 2.0, 3.0, 1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0);
    surface = b"IDP3"
        + b"body"
        + bytes(60)
        + struct.pack("<10i", 0, 1, 1, 3, 1, 108, 120, 188, 212, 236);
    triangle = struct.pack("<3i", 0, 1, 2);
    shader = b"models/test" + bytes(53) + bytes(4);
    uv = struct.pack("<6f", 0.0, 0.0, 1.0, 0.0, 0.0, 1.0);
    vertices = struct.pack("<12h", -64, 0, 0, 0, 64, 0, 0, 0, 0, 64, 0, 0);
    return header + frame + tag + surface + triangle + shader + uv + vertices;
}
