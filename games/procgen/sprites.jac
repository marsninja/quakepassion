import math;
import struct;
def sprite_picture(name: str, w: int, h: int, phase: float) -> Picture;
def spr_bytes(header: bytes, frames: list[tuple[int, int, int, int, bytes]]) -> bytes;
def sp2_bytes(frames: list[tuple[int, int, int, int, str]]) -> bytes;
