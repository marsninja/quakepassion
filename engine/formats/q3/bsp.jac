import math;
import struct;
def lightmap_coordinate(data: bytes, p: int) -> float;

def add_vertex(face: Face, v: Vertex);
def patch_grid(
    face: Face,
    controls: list[Vertex],
    width: int,
    height: int,
    subdivisions: float = CURVE_SUBDIVISIONS,
) -> CurveGrid;
def emit_grid(face: Face, grid: CurveGrid);
def tessellate(
    face: Face,
    controls: list[Vertex],
    width: int,
    height: int,
    subdivisions: float = CURVE_SUBDIVISIONS,
);

def int_vec(data: bytes, p: int) -> Vec3;
def parse_q3(data: bytes, subdivisions: float = CURVE_SUBDIVISIONS) -> Bsp;
