import math;
def:priv swung(vector: Vec3, axis: Vec3, angle: float) -> Vec3;
def point_swung(point: Vec3, pivot: Vec3, axis: Vec3, degrees: float) -> Vec3;
def points_swung(
    points: list[Vec3],
    held: list[int],
    weights: list[float],
    pivot: Vec3,
    axis: Vec3,
    degrees: float,
) -> list[Vec3];
def points_carried(
    points: list[Vec3], held: list[int], weights: list[float], delta: Vec3
) -> list[Vec3];
def grip_with(
    held: list[int], weights: list[float], more: list[int], weight: float
) -> tuple[list[int], list[float]];
def grip_without(
    held: list[int], weights: list[float], fewer: list[int]
) -> tuple[list[int], list[float]];
def grip_share(held: list[int], weights: list[float], point: int) -> float;
def shares_beside(taken: float, others: list[float]) -> list[float];
def bone_distance(head: Vec3, tail: Vec3, point: Vec3) -> float;
def nearest_bones(heads: list[Vec3], tails: list[Vec3], points: list[Vec3]) -> list[int];
def frames_spread(
    poses: list[list[Vec3]], first: int, last: int, only: list[int] = []
) -> list[list[Vec3]];
def tint_mixed(tints: list[int], weights: list[float], plain: int) -> int;

glob BONE_TINTS: list[int] = [
    0xffc94d, 0x5b8def, 0xe5484d, 0x4cc38a, 0xc76bff, 0xff8a3d, 0x3dd6d0, 0xf06bb0,
];
