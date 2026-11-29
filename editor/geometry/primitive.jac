import math;
def primitive_base(normal: Vec3) -> list[Vec3];
def mapping_of_primitive(plane: Plane3, matrix: list[float], wide: int, tall: int) -> Mapping;
def primitive_of_mapping(plane: Plane3, mapping: Mapping, wide: int, tall: int) -> list[float];
def primitive_place(plane: Plane3, matrix: list[float], point: Vec3) -> list[float];
