impl md3_model(name: str, empty: bool) -> bytes {
    extra = 108 if empty else 0;
    header = b"IDP3"
        + struct.pack("<i", 15)
        + bytes(64)
        + struct.pack("<9i", 0, 1, 1, 2 if empty else 1, 0, 108, 164, 276, 512 + extra);
    frame = bytes(40) + b"idle" + bytes(12);
    tag = b"tag_weapon"
        + bytes(54)
        + struct.pack("<12f", 1.0, 2.0, 3.0, 1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0);
    label = name.encode("utf-8");
    surface = b"IDP3"
        + label
        + bytes(64 - len(label))
        + struct.pack("<10i", 0, 1, 1, 3, 1, 108, 120, 188, 212, 236);
    triangle = struct.pack("<3i", 0, 1, 2);
    shader = b"models/test" + bytes(53) + bytes(4);
    uv = struct.pack("<6f", 0.0, 0.0, 1.0, 0.0, 0.0, 1.0);
    vertices = struct.pack("<12h", -64, 0, 0, 0, 64, 0, 0, 0, 0, 64, 0, 0);
    hollow = b"IDP3"
        + b"u_vest"
        + bytes(58)
        + struct.pack("<10i", 0, 1, 0, 0, 0, 108, 108, 108, 108, 108);
    return header
        + frame
        + tag
        + surface
        + triangle
        + shader
        + uv
        + vertices
        + (hollow if empty else b"");
}
