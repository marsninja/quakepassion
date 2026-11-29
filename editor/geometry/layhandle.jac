import math;
def:priv plane_frame(normal: Vec3) -> list[Vec3];
def:priv turned_in(vector: Vec3, normal: Vec3, angle: float) -> Vec3;
def onto_plane(plane: Plane3, point: Vec3) -> Vec3;
def lay_arms(normal: Vec3, mapping: Mapping, wide: float, tall: float) -> list[Vec3] | None;
def swept_between(first: Vec3, second: Vec3, normal: Vec3) -> float;
def lay_dragged(
    plane: Plane3,
    mapping: Mapping,
    anchor: Vec3,
    sizes: list[float],
    part: int,
    toward: Vec3,
    how: str = "",
    turn_step: float = 0.0,
) -> Mapping | None;
