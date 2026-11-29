import math;

glob BRUSH_REACH: float = 65536.0;

glob BRUSH_EPSILON: float = 0.01;

obj Plane3 {
    has normal: Vec3,
        dist: float;
    def side(point: Vec3) -> float;

    def moved(delta: Vec3) -> Plane3;

    def flipped -> Plane3;
}

def plane_through(a: Vec3, b: Vec3, c: Vec3) -> Plane3 | None;

obj Mapping {
    has s_axis: Vec3 = Vec3(x=1.0),
        t_axis: Vec3 = Vec3(y=-1.0),
        s_shift: float = 0.0,
        t_shift: float = 0.0,
        s_scale: float = 1.0,
        t_scale: float = 1.0,
        rotation: float = 0.0;
    def texel(point: Vec3) -> list[float];
}

def classic_axes(normal: Vec3) -> list[Vec3];
def classic_mapping(
    normal: Vec3, s_shift: float, t_shift: float, rotation: float, s_scale: float, t_scale: float
) -> Mapping;

obj Side {
    has plane: Plane3,
        points: list[Vec3] = [],
        material: str = "",
        mapping: Mapping = Mapping(),
        contents: int = 0,
        flags: int = 0,
        value: int = 0;
}

def plane_winding(plane: Plane3) -> list[Vec3];
def clip_winding(points: list[Vec3], plane: Plane3) -> list[Vec3];
def brush_windings(sides: list[Side]) -> list[list[Vec3]];
def tidy_winding(points: list[Vec3]) -> list[Vec3];
def box_sides(low: Vec3, high: Vec3, material: str = "") -> list[Side];
def windings_bounds(windings: list[list[Vec3]]) -> list[Vec3] | None;
def brush_holds(sides: list[Side], point: Vec3) -> bool;
def ray_enters_brush(sides: list[Side], start: Vec3, direction: Vec3) -> tuple[float, int];
def winding_area(points: list[Vec3]) -> float;
def brush_volume(sides: list[Side]) -> float;
def side_on(side: Side, plane: Plane3) -> Side;
def clip_sides(
    sides: list[Side], plane: Plane3, material: str = ""
) -> tuple[list[Side], list[Side]];
def turned_z(vector: Vec3, angle: float) -> Vec3;
def:priv settled(value: float) -> float;

def:priv settled_vector(vector: Vec3) -> Vec3;
def side_turned(side: Side, pivot: Vec3, angle: float) -> Side;
def cylinder_sides(low: Vec3, high: Vec3, count: int = 12, material: str = "") -> list[Side];
def wedge_sides(low: Vec3, high: Vec3, material: str = "") -> list[Side];
