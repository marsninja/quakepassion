import math;

obj PatchPlane {
    has normal: Vec3,
        dist: float;
}

obj PatchFacet {
    has surface: int = -1,
        borders: list[int] = [],
        inward: list[bool] = [],
        mins: Vec3 = Vec3(),
        maxs: Vec3 = Vec3(),
        bounded: bool = False;
    def outward(planes: list[PatchPlane]) -> list[PatchPlane];
}

obj PatchGrid {
    has points: list[list[Vec3]] = [],
        wrap_width: bool = False,
        wrap_height: bool = False;

    def width -> int;

    def height -> int;
    def set_wrap_width;
    def subdivide_columns;
    def remove_degenerate_columns;
    def transpose;
}

def patch_needs_subdivision(a: Vec3, b: Vec3, c: Vec3) -> bool;
def patch_points_match(a: Vec3, b: Vec3) -> bool;
def patch_plane_match(plane: PatchPlane, normal: Vec3, dist: float) -> int;
def:priv side_of(point: Vec3, plane: PatchPlane, epsilon: float) -> int;
def:priv base_winding(plane: PatchPlane) -> list[Vec3];
def:priv chop_winding(points: list[Vec3], plane: PatchPlane, epsilon: float) -> list[Vec3];
def:priv facet_winding(facet: PatchFacet, planes: list[PatchPlane], skip_own: bool) -> list[Vec3];

obj PatchCollide {
    has mins: Vec3 = Vec3(),
        maxs: Vec3 = Vec3(),
        planes: list[PatchPlane] = [],
        facets: list[PatchFacet] = [];
    def find_plane(a: Vec3, b: Vec3, c: Vec3) -> int;
    def find_plane2(plane: PatchPlane) -> tuple[int, bool];

    def add_plane(plane: PatchPlane) -> int;
    def grid_plane(grid_planes: list[list[list[int]]], i: int, j: int, tri: int) -> int;
    def edge_plane(
        grid: PatchGrid, grid_planes: list[list[list[int]]], i: int, j: int, k: int
    ) -> int;
    def set_border_inward(facet: PatchFacet, grid: PatchGrid, i: int, j: int, which: int);
    def validate_facet(facet: PatchFacet) -> bool;
    def add_bevel(facet: PatchFacet, plane: PatchPlane, slanted: bool, winding: list[Vec3]) -> bool;
    def add_facet_bevels(facet: PatchFacet);
    def keep_facet(facet: PatchFacet);
    def from_grid(grid: PatchGrid);
}

def:priv winding_bounds(points: list[Vec3]) -> list[Vec3];
def:priv snap_patch_vector(v: Vec3) -> Vec3;
def generate_patch_collide(width: int, height: int, points: list[Vec3]) -> PatchCollide;
