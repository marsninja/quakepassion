import math;

glob CURVE_GRID_LIMIT: int = 65;

glob CURVE_SUBDIVISIONS: float = 4.0;

glob CURVE_COLINEAR: float = 999.0;

obj Vertex {
    has pos: Vec3 = Vec3(),
        normal: Vec3 = Vec3(),
        s: float = 0.0,
        t: float = 0.0,
        ls: float = 0.0,
        lt: float = 0.0,
        colors: list[float] = [];
}

def lerp_vertex(a: Vertex, b: Vertex) -> Vertex;

obj CurveGrid {
    has width: int = 0,
        height: int = 0,
        rows: list[list[Vertex]] = [],
        width_errors: list[float] = [],
        height_errors: list[float] = [],
        lod_origin: Vec3 = Vec3(),
        lod_radius: float = 0.0,
        lod_fixed: int = 0,
        stitched: bool = False,
        reshaped: bool = False;
    def border(side: int) -> list[Vertex];
    def insert_column(column: int, row: int, point: Vec3, error: float = 0.0);
    def insert_row(row: int, column: int, point: Vec3, error: float = 0.0);
}

glob CURVE_NEIGHBORS: list[list[int]] = [
    [0, 1],
    [1, 1],
    [1, 0],
    [1, -1],
    [0, -1],
    [-1, -1],
    [-1, 0],
    [-1, 1],
];
def grid_wraps(grid: CurveGrid, rows: bool) -> bool;
def make_mesh_normals(grid: CurveGrid);
def transposed(rows: list[list[Vertex]]) -> list[list[Vertex]];
def curve_error(a: Vec3, b: Vec3, c: Vec3) -> float;
def subdivide_patch(
    width: int, height: int, points: list[Vertex], subdivisions: float = CURVE_SUBDIVISIONS
) -> CurveGrid;
def points_meet(a: Vec3, b: Vec3, slack: float) -> bool;
def merged_points(rim: list[Vertex]) -> bool;
def stitch_patches(first: CurveGrid, second: CurveGrid) -> bool;
def stitch_all_patches(grids: list[CurveGrid]) -> int;
def same_lod_group(first: CurveGrid, second: CurveGrid) -> bool;
def fix_shared_lod_errors(grids: list[CurveGrid], start: int, first: CurveGrid);
def fix_all_shared_lod_errors(grids: list[CurveGrid]);
