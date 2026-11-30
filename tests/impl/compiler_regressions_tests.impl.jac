impl Flood.flood with Spot entry {
    self.visited += 1;
    nbrs = [here -->];
    for i in range(len(nbrs)) {
        visit [nbrs[i]];
    }
}

impl build_and_run(folder: Path, name: str) -> str {
    binary = folder / name;
    subprocess.run(
        [os.environ.get("NEOJAC", "neojac"), "build", str(folder / "main.jac"), "-o", str(binary)],
        check=True,
        timeout=120,
    );
    result = subprocess.run([str(binary)], capture_output=True, text=True, check=True, timeout=10);
    return result.stdout.strip();
}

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

impl quake3_archive -> str {
    assets = os.environ.get("QP_ASSETS", os.path.expanduser("~/quake-assets"));
    path = assets + "/baseq3/pak0.pk3";
    return path if os.path.exists(path) else "";
}
