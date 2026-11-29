impl directory_names(path: str) -> int {
    count = 0;
    for filename in sorted(os.listdir(path)) {
        count += len(filename);
    }
    return count;
}

impl entity_origin(fields: dict[str, str]) -> float {
    coords = fields.get("origin", "0 0 0").split();
    return float(coords[0]);
}

impl lightmap_byte(value: int) -> int {
    pixels = bytearray(b"\xff\xff\xff\xff");
    pixels[0] = value;
    return int(pixels[0]);
}
