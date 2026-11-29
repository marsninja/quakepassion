import math;

glob PRIMITIVE_KINDS: list[str] = ["sphere", "dome", "cone", "bicone", "cylinder", "fan", "torus"];
def:priv ring(
    made: Mesh, low: Vec3, high: Vec3, count: int, height: float, share: float, down: float
) -> int;
def:priv single(made: Mesh, at: Vec3, across: float, down: float) -> int;
def:priv band(made: Mesh, lower: int, upper: int, count: int);
def:priv cap(made: Mesh, around: int, tip: int, count: int, up: bool);
def primitive_mesh(kind: str, low: Vec3, high: Vec3, count: int = 12, tube: int = 6) -> Mesh;
