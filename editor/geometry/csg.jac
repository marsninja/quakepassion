glob CSG_SLIVER: float = 0.001;
def same_plane(first: Plane3, second: Plane3) -> bool;
def pruned_sides(sides: list[Side]) -> list[Side];
def common_sides(first: list[Side], second: list[Side]) -> list[Side];
def:priv axial(plane: Plane3) -> bool;
def carve_sides(target: list[Side], cutter: list[Side], lined: bool = False) -> list[list[Side]]
    | None;
def hollow_sides(sides: list[Side], thickness: float) -> list[list[Side]];
def:priv on_grid(value: float) -> float;
def brush_corners(sides: list[Side]) -> list[Vec3];
def merged_sides(first: list[Side], second: list[Side]) -> list[Side];
def:priv nearest_side(like: list[Side], normal: Vec3) -> Side | None;
def hull_sides(corners: list[Vec3], like: list[Side], material: str = "") -> list[Side];
def corners_moved(sides: list[Side], spots: list[Vec3], delta: Vec3) -> list[Side];
def brush_edges(sides: list[Side]) -> list[list[Vec3]];
def joined_pieces(pieces: list[list[Side]]) -> list[list[Side]];
