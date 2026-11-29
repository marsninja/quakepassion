def lattice_edges(rows: list[list[Vec3]]) -> list[list[Vec3]];
def patch_takes(width: int, height: int, points: list[Vec3]) -> bool;
def render_rows(
    width: int, height: int, points: list[Vec3], subdivisions: float = CURVE_SUBDIVISIONS
) -> list[list[Vec3]];
def collide_rows(width: int, height: int, points: list[Vec3]) -> list[list[Vec3]];
