import math;
def worldspawn_fields(data: bytes) -> dict[str, str];

def texture_names(data: bytes) -> list[str];

def parse_wal(data: bytes, name: str) -> Texture;

def parse_q2(data: bytes, textures: list[Texture]) -> Bsp;
