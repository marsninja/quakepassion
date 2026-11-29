impl about(a: float, b: float, slack: float = 0.01) -> bool {
    return abs(a - b) < slack;
}

impl tone(rate: int, cycles: float, seconds: float) -> Sound {
    made = Sound(rate=rate);
    for index in range(int(float(rate) * seconds)) {
        made.samples.append(0.5 * math.sin(2.0 * math.pi * cycles * float(index) / float(rate)));
    }
    return made;
}

impl stereo(rate: int, cycles: float, seconds: float) -> bytes {
    body = bytearray();
    for index in range(int(float(rate) * seconds)) {
        left = int(
            round(0.5 * math.sin(2.0 * math.pi * cycles * float(index) / float(rate)) * 32767.0)
        );
        body.extend(struct.pack("<hh", left, 0));
    }
    out = bytearray();
    out.extend(b"RIFF");
    out.extend(struct.pack("<I", 36 + len(body)));
    out.extend(b"WAVEfmt ");
    out.extend(struct.pack("<IHHIIHH", 16, 1, 2, rate, rate * 4, 4, 16));
    out.extend(b"data");
    out.extend(struct.pack("<I", len(body)));
    out.extend(body);
    return bytes(out);
}

impl wal(name: str, wide: int, tall: int) -> bytes {
    raw = name.encode("utf-8");
    out = bytearray(raw + bytes(32 - len(raw)));
    out.extend(struct.pack("<II", wide, tall));
    at = 100;
    for level in range(4) {
        out.extend(struct.pack("<I", at));
        at += (wide >> level) * (tall >> level);
    }
    out.extend(bytes(32));
    out.extend(struct.pack("<iii", 0, 0, 0));
    for level in range(4) {
        out.extend(bytes([level + 1 for index in range((wide >> level) * (tall >> level))]));
    }
    return bytes(out);
}
