import math;
import struct;
def places_box(uvs: list[float], picks: list[int]) -> list[float];
def places_moved(uvs: list[float], picks: list[int], across: float, down: float) -> list[float];
def places_scaled(uvs: list[float], picks: list[int], across: float, down: float) -> list[float];
def places_turned(uvs: list[float], picks: list[int], degrees: float) -> list[float];
def places_flipped(uvs: list[float], picks: list[int], way: str) -> list[float];
def places_projected(
    mesh: Mesh, picks: list[int], axis: int, onto: list[float] = [0.0, 0.0, 1.0, 1.0]
) -> list[float];

obj Skin {
    has width: int = 64,
        height: int = 64,
        texels: bytearray = bytearray();
    def at(x: int, y: int) -> list[int];
}

def skin_filled(width: int, height: int, color: list[int]) -> Skin;
def skin_dab(
    skin: Skin,
    u: float,
    v: float,
    radius: float,
    color: list[int],
    soft: bool = False,
    strength: float = 1.0,
    pattern: str = "solid",
    grain: int = 4,
) -> int;
def skin_colour(skin: Skin, u: float, v: float) -> list[int];
def place_under(mesh: Mesh, start: Vec3, along: Vec3) -> list[float] | None;
def skin_tga(skin: Skin) -> bytes;
def tga_skin(data: bytes) -> Skin | None;
