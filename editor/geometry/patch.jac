import math;
def points_text(points: list[Vec3]) -> str;
def points_from(text: str, count: int) -> list[Vec3] | None;
def:priv curve_at(a: Vec3, b: Vec3, c: Vec3, t: float) -> Vec3;
def patch_surface(
    points: list[Vec3], width: int, height: int, steps: int = 4
) -> tuple[int, int, list[Vec3]];
def patch_brushes(
    points: list[Vec3],
    width: int,
    height: int,
    steps: int = 4,
    thickness: float = 8.0,
    material: str = "",
    like: list[Side] = [],
    places: list[float] = [],
) -> list[list[Side]];

glob PATCH_KINDS: list[str] = ["sheet", "arch", "bevel", "cylinder", "cone", "endcap"];
def patch_points(kind: str, low: Vec3, high: Vec3) -> tuple[int, int, list[Vec3]];
def points_shifted(text: str, delta: Vec3) -> str;
def points_carried(text: str, pivot: Vec3, across: Vec3, along: Vec3, upward: Vec3) -> str;
def points_reversed(text: str, width: int) -> str;
def grid_grown(
    points: list[Vec3], width: int, height: int, way: str
) -> tuple[int, int, list[Vec3]];
def grid_shrunk(
    points: list[Vec3], width: int, height: int, way: str
) -> tuple[int, int, list[Vec3]];
def places_text(places: list[float]) -> str;
def places_from(text: str, count: int) -> list[float];
def places_even(width: int, height: int, wide: float, tall: float) -> list[float];
def places_projected_from(points: list[Vec3], mapping: Mapping) -> list[float];
def places_slid(
    places: list[float], width: int, height: int, way: str, which: int, across: float, down: float
) -> list[float];
