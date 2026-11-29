impl two_symbol_rows -> bytes {
    row = bytearray(256);
    row[1] = 1;
    row[2] = 1;
    return bytes(row) * 256;
}

impl tiny_film(frames: int) -> bytes {
    data = struct.pack("<5i", 2, 2, 14, 1, 1) + two_symbol_rows();
    for index in range(frames) {
        block = struct.pack("<i", 4) + bytes([6]);
        if index == 0 {
            palette = bytearray(768);
            palette[3] = 10;
            palette[6] = 20;
            data += struct.pack("<i", 1) + bytes(palette);
        } else {
            data += struct.pack("<i", 0);
        }
        data += struct.pack("<i", len(block)) + block + bytes([128 + index]);
    }
    return data + struct.pack("<i", 2);
}

impl roq_chunk(kind: int, argument: int, payload: bytes) -> bytes {
    return struct.pack("<HIH", kind, len(payload), argument) + payload;
}

impl tiny_roq -> bytes {
    codebook = bytes([255, 255, 255, 255, 128, 128, 0, 0, 0, 0, 128, 128]) + bytes([0, 1, 1, 0]);
    first = bytes([0x00, 0xAA, 0, 0, 0, 0]);
    second = bytes([0xD2, 0x1E, 0xC8, 0, 1, 1, 1, 1, 0x88, 0]);
    return struct.pack("<HIH", 0x1084, 0xFFFFFFFF, 30)
        + roq_chunk(0x1001, 0, struct.pack("<4H", 16, 16, 8, 4))
        + roq_chunk(0x1021, 0x1020, bytes([1, 129, 2, 130]))
        + roq_chunk(0x1002, 0x0201, codebook)
        + roq_chunk(0x1011, 0, first)
        + roq_chunk(0x1020, 16, bytes([3, 131]))
        + roq_chunk(0x1011, 0, second)
        + roq_chunk(0x1011, 0, first);
}

impl roq_white(pixels: bytes, x: int, y: int) -> bool {
    at = (y * 16 + x) * 4;
    colour = pixels[at:at + 4];
    assert colour == bytes([255, 255, 255, 255]) or colour == bytes([1, 0, 1, 255]), str(x)
        + ","
        + str(y);
    return colour[0] == 255;
}

impl tone(count: int, value: int) -> bytes {
    return b"RIFF"
        + struct.pack("<I", 36 + count)
        + b"WAVE"
        + b"fmt "
        + struct.pack("<IHHIIHH", 16, 1, 1, 100, 100, 1, 8)
        + b"data"
        + struct.pack("<I", count)
        + bytes([value] * count);
}
