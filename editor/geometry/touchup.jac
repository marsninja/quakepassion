def corner_near(origin: Vec3, cols: int, rows: int, cell: float, x: float, y: float) -> list[int];
def cell_at(origin: Vec3, cols: int, rows: int, cell: float, x: float, y: float) -> list[int];
def kin_corners(
    heights: list[float], cols: int, rows: int, col: int, row: int, variance: float = 0.0
) -> list[int];
def cell_level(heights: list[float], cols: int, col: int, row: int) -> float;
def kin_cells(
    heights: list[float], cols: int, rows: int, col: int, row: int, variance: float = 0.0
) -> list[int];
def cells_corners(cols: int, rows: int, cells: list[int]) -> list[int];
def corners_lifted(heights: list[float], picks: list[int], amount: float) -> list[float];
def cells_outline(
    heights: list[float],
    cols: int,
    rows: int,
    cells: list[int],
    origin: Vec3,
    cell: float,
    base: float = 16.0,
) -> list[list[Vec3]];
