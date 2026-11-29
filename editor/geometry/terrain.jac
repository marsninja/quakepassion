import math;
def heights_text(heights: list[float]) -> str;
def heights_from(text: str, cols: int, rows: int) -> list[float] | None;
def flat_heights(cols: int, rows: int, height: float = 0.0) -> list[float];
def terrain_brushes(
    origin: Vec3,
    cols: int,
    rows: int,
    cell: float,
    heights: list[float],
    base: float = 16.0,
    material: str = "",
    like: list[list[Side]] = [],
    pattern: str = "",
) -> list[list[Side]];
def sculpted(
    heights: list[float],
    origin: Vec3,
    cols: int,
    rows: int,
    cell: float,
    x: float,
    y: float,
    radius: float,
    amount: float,
    how: str = "raise",
) -> list[float];
def lifted(
    heights: list[float],
    origin: Vec3,
    cols: int,
    rows: int,
    cell: float,
    low: Vec3,
    high: Vec3,
    amount: float,
    falloff: float = 0.0,
) -> list[float];
def heights_image(heights: list[float], cols: int, rows: int) -> str;
def image_heights(data: bytes, tallest: float = 256.0) -> tuple[int, int, list[float]] | None;
def falloff_of(word: str, wide: float, deep: float) -> float;
