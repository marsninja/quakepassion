import math;
def side_like(side: Side, material: str | None = None, mapping: Mapping | None = None) -> Side;
def mapping_slid(mapping: Mapping, s: float, t: float) -> Mapping;
def mapping_sized(mapping: Mapping, s_scale: float, t_scale: float) -> Mapping;
def spun_about(vector: Vec3, axis: Vec3, angle: float) -> Vec3;

def:priv whole(value: float) -> float;

def:priv whole_vector(vector: Vec3) -> Vec3;
def mapping_spun(mapping: Mapping, degrees: float) -> Mapping;
def mapping_flat(normal: Vec3) -> Mapping;
def mapping_fitted(
    mapping: Mapping,
    outline: list[Vec3],
    width: int,
    height: int,
    across: float = 1.0,
    down: float = 1.0,
) -> Mapping;
def:priv mapping_carried(mapping: Mapping, pivot: Vec3, s_after: Vec3, t_after: Vec3) -> Mapping;
def side_stretched(side: Side, pivot: Vec3, factors: Vec3) -> Side;
def axis_vector(axis: int) -> Vec3;
def side_spun(side: Side, pivot: Vec3, axis: int, angle: float) -> Side;
def mapping_plain(normal: Vec3) -> Mapping;
def mapping_same(first: Mapping, second: Mapping) -> bool;
def mapping_min_fitted(mapping: Mapping, outline: list[Vec3], width: int, height: int) -> Mapping;
def mapping_wrapped(mapping: Mapping, source: Plane3, target: Plane3) -> Mapping | None;
def mapping_bad(mapping: Mapping) -> bool;
def mapping_through(points: list[Vec3], texels: list[float]) -> Mapping | None;
def mapping_place(mapping: Mapping, point: Vec3) -> list[float];
