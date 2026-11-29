impl warps_name(name: str) -> bool {
    tail = name.split("/")[-1].split(":")[-1];
    return tail.startswith("*");
}

impl frames_rate(material: str) -> float {
    return 2.0 if material.startswith("q2:") else 5.0;
}

impl frame_now(count: int, clock: float, rate: float, lead: int = 0) -> int {
    if count <= 1 {
        return 0;
    }
    return (max(0, lead) + int(max(0.0, clock) * rate)) % count;
}

impl warped(rgba: bytes, width: int, height: int, clock: float) -> bytes {
    if width <= 0 or height <= 0 or len(rgba) < width * height * 4 {
        return rgba;
    }
    made = bytearray(width * height * 4);
    along = [
        int(
            round((float(width) / 8.0) * math.sin(2.0 * math.pi * float(y) / float(height) + clock))
        )
        for y in range(height)
    ];
    down = [
        int(
            round((float(height) / 8.0) * math.sin(2.0 * math.pi * float(x) / float(width) + clock))
        )
        for x in range(width)
    ];
    for y in range(height) {
        for x in range(width) {
            sx = (x + along[y]) % width;
            sy = (y + down[x]) % height;
            source = (sy * width + sx) * 4;
            at = (y * width + x) * 4;
            made[at] = u8(rgba[source]);
            made[at + 1] = u8(rgba[source + 1]);
            made[at + 2] = u8(rgba[source + 2]);
            made[at + 3] = u8(rgba[source + 3]);
        }
    }
    return bytes(made);
}
