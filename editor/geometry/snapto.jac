def loop_inside(loop: list[int], x: int, y: int) -> bool;
def loop_thinned(loop: list[int], most: int = 48) -> list[int];
def:priv nearest_on(point: Vec3, first: Vec3, second: Vec3) -> Vec3;
def:priv nearest_within(point: Vec3, outline: list[Vec3]) -> Vec3 | None;
def snapped_move(
    moving: list[Vec3],
    delta: Vec3,
    corners: list[Vec3],
    edges: list[list[Vec3]],
    faces: list[list[Vec3]],
    how: str,
    reach: float,
) -> Vec3;
