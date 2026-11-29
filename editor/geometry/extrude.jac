import math;

glob PROFILE_KINDS: list[str] = ["square", "round", "ridge", "ell", "tee", "channel", "rail"];
def profile_pieces(kind: str, count: int = 8) -> list[list[tuple[float, float]]];
def profile_of(sides: list[Side]) -> tuple[list[tuple[float, float]], float, float];
def:priv distinct(path: list[Vec3]) -> list[Vec3];
def sweep_frame(along: Vec3) -> list[Vec3];
def:priv meets(start: Vec3, along: Vec3, spot: Vec3, normal: Vec3) -> Vec3;
def:priv joint(before: Vec3, after: Vec3) -> Vec3;
def sweep_brushes(
    pieces: list[list[tuple[float, float]]],
    path: list[Vec3],
    wide: float,
    tall: float,
    material: str = "",
    closed: bool = False,
) -> list[list[Side]];
