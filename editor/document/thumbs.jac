def sketch_edges(brushes: list[list[Side]]) -> list[tuple[Vec3, Vec3]];
def seen_from_corner(point: Vec3) -> tuple[float, float];
def line_texels(x0: int, y0: int, x1: int, y1: int) -> list[tuple[int, int]];
def sketch(
    edges: list[tuple[Vec3, Vec3]], width: int, height: int, red: int, green: int, blue: int
) -> bytes;
def waveform(
    samples: bytes,
    wide: int,
    channels: int,
    width: int,
    height: int,
    red: int,
    green: int,
    blue: int,
) -> bytes;
