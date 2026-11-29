import struct;
def halved(picture: Picture, glow: list[float]) -> tuple[Picture, list[float]];
def mip_levels(paint: Paint, palette: Palette, glows: bool) -> list[bytes];

def:priv fixed_name(name: str, size: int) -> bytes;
def miptex_bytes(name: str, paint: Paint, palette: Palette, sky: bool = False) -> bytes;
def wal_bytes(
    name: str, paint: Paint, palette: Palette, next_name: str, flags: int, contents: int, value: int
) -> bytes;
def pcx_bytes(indices: bytes, w: int, h: int, palette: Palette) -> bytes;
def tga_bytes(picture: Picture, keep_alpha: bool = True) -> bytes;

def:priv channel(value: float) -> int;
def wav_bytes(samples: list[float], rate: int, bits: int = 16, loop: int = -1) -> bytes;
def qpic_bytes(indices: bytes, w: int, h: int) -> bytes;
def wad2_bytes(lumps: list[tuple[str, int, bytes]]) -> bytes;
def indexed(picture: Picture, palette: Palette, clear: int, avoid_zero: bool = False) -> bytes;

obj ArchiveWriter {
    has path: str,
        zip: bool = False,
        at: int = 0,
        directory: bytearray = bytearray(),
        count: int = 0,
        names: set[str] = set();

    def begin;
    def add(name: str, data: bytes);
    def finish;
}
