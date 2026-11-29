import math;
def world_axes -> list[Vec3];
def ordered_axes(found: list[Vec3]) -> list[Vec3];
def brush_axes(sides: list[Side]) -> list[Vec3];
def facing_axes(degrees: float) -> list[Vec3];
def kept_to_axis(shift: Vec3, axis: Vec3, step: float) -> Vec3;
