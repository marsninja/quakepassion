import struct;
def rgba_halved(rgba: bytes, width: int, height: int) -> bytes;
def mip_indices(rgba: bytes, width: int, height: int, palette: bytes) -> list[bytes];
def texture_refusal(width: int, height: int) -> str;
def:priv fixed_name(name: str, size: int) -> bytes;
def write_wal(
    name: str,
    rgba: bytes,
    width: int,
    height: int,
    palette: bytes,
    flags: int = 0,
    contents: int = 0,
    value: int = 0,
    next_name: str = "",
) -> bytes;
def write_miptex(name: str, rgba: bytes, width: int, height: int, palette: bytes) -> bytes;
def write_wad(textures: list[tuple[str, bytes]]) -> bytes;
def texture_short(material: str) -> str;
