import math;
def:priv tidy(value: float) -> float;

def:priv spot(x: float, y: float, z: float) -> Vec3;
def:priv shell(corners: list[Vec3], material: str) -> list[Side];
def cone_brushes(low: Vec3, high: Vec3, count: int = 12, material: str = "") -> list[list[Side]];
def ball_brushes(
    low: Vec3, high: Vec3, count: int = 8, material: str = "", dome: bool = False
) -> list[list[Side]];
def stair_brushes(low: Vec3, high: Vec3, steps: int = 8, material: str = "") -> list[list[Side]];
def spiral_brushes(
    low: Vec3, high: Vec3, steps: int = 12, material: str = "", turns: float = 1.0
) -> list[list[Side]];
def:priv ring_brushes(
    low: Vec3,
    high: Vec3,
    count: int,
    thickness: float,
    material: str,
    upright: bool,
    sweep: float,
    start: float,
) -> list[list[Side]];
def arch_brushes(
    low: Vec3, high: Vec3, count: int = 8, thickness: float = 16.0, material: str = ""
) -> list[list[Side]];
def pipe_brushes(
    low: Vec3, high: Vec3, count: int = 12, thickness: float = 16.0, material: str = ""
) -> list[list[Side]];
def bicone_brushes(low: Vec3, high: Vec3, count: int = 12, material: str = "") -> list[list[Side]];
def torus_brushes(
    low: Vec3, high: Vec3, count: int = 12, thickness: float = 16.0, material: str = ""
) -> list[list[Side]];
def xtree_brushes(low: Vec3, high: Vec3, count: int = 2, material: str = "") -> list[list[Side]];
def:priv fan_brushes(
    low: Vec3,
    high: Vec3,
    count: int,
    material: str,
    hub_x: float,
    hub_z: float,
    reach_x: float,
    reach_z: float,
    start: float,
    sweep: float,
) -> list[list[Side]];
def cap_brushes(low: Vec3, high: Vec3, count: int = 8, material: str = "") -> list[list[Side]];
def corner_brushes(low: Vec3, high: Vec3, count: int = 6, material: str = "") -> list[list[Side]];
def column_brushes(low: Vec3, high: Vec3, count: int = 8, material: str = "") -> list[list[Side]];
def landing_brushes(low: Vec3, high: Vec3, steps: int = 8, material: str = "") -> list[list[Side]];
def caulked(brushes: list[list[Side]], material: str = "caulk") -> list[list[Side]];
def level_fan_brushes(
    low: Vec3, high: Vec3, count: int = 8, material: str = ""
) -> list[list[Side]];

glob SHAPE_KINDS: list[str] = [
    "cone",
    "pyramid",
    "ball",
    "dome",
    "stairs",
    "spiral",
    "arch",
    "pipe",
    "bicone",
    "torus",
    "xtree",
    "cap",
    "corner",
    "bevel",
    "column",
    "landing",
    "fan",
];

def shape_brushes(
    kind: str, low: Vec3, high: Vec3, count: int = 0, thickness: float = 16.0, material: str = ""
) -> list[list[Side]];
