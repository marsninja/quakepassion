impl png_chunk(kind: bytes, payload: bytes) -> bytes {
    return struct.pack(">I", len(payload))
        + kind
        + payload
        + struct.pack(">I", zlib.crc32(kind + payload));
}

impl png_data(width: int, height: int, kind: int, scanlines: bytes) -> bytes {
    header = struct.pack(">IIBBBBB", width, height, 8, kind, 0, 0, 0);
    return b"\x89PNG\r\n\x1a\n"
        + png_chunk(b"IHDR", header)
        + png_chunk(b"IDAT", zlib.compress(scanlines))
        + png_chunk(b"IEND", b"");
}
