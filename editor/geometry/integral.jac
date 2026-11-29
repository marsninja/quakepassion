import math;

def:priv near_whole(value: float) -> float;
def:priv on_grid(point: Vec3, grid: float) -> Vec3;
def:priv plane_of(points: list[Vec3], facing: Vec3) -> Plane3 | None;
def faces_astray(sides: list[Side], chosen: list[int], grid: float = 1.0) -> float;
def sides_integral(sides: list[Side], chosen: list[int], grid: float = 1.0) -> list[Side];
def normal_snapped(normal: Vec3, step: float = 15.0) -> Vec3;
def sides_angled(sides: list[Side], chosen: list[int], step: float = 15.0) -> list[Side];
