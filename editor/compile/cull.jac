import math;

glob CULL_EPSILON: float = 0.01,
     CULL_CELL: float = 256.0,
     CUT_SLICE: int = 400;
def split_polygon(points: list[Vec3], normal: Vec3, dist: float) -> list[list[Vec3]];
def polygon_kept(points: list[Vec3]) -> bool;

obj FaceCutter {
    has brushes: list[list[Side]] = [],
        lows: list[Vec3] = [],
        highs: list[Vec3] = [],
        buckets: dict[int, list[int]] = {};

    def cutter_key(ix: int, iy: int, iz: int) -> int;
    def add(sides: list[Side], outlines: list[list[Vec3]]) -> int;
    def near(points: list[Vec3], owner: int) -> list[int];
    def outside_of(
        points: list[Vec3], normal: Vec3, dist: float, owner: int, other: int
    ) -> list[list[Vec3]];
    def pieces(owner: int, outline: list[Vec3], normal: Vec3, dist: float) -> list[list[Vec3]];
    def piece_steps(
        owner: int, outline: list[Vec3], normal: Vec3, dist: float, found: list[list[Vec3]]
    ) -> Iterator[str];
}

def material_clear(name: str) -> bool;
