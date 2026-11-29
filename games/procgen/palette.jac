import math;

obj Family {
    has dark: Rgb,
        light: Rgb,
        falling: bool = False;
}

def family_shades(family: Family) -> list[Rgb];
def quake_families -> list[Family];
def quake_fullbrights -> list[Rgb];
def quake2_families -> list[Family];

obj Palette {
    has colours: list[Rgb] = [],
        lit_count: int = 256,
        table: list[int] = [],
        table_count: int = 0;
    def bytes768 -> bytes;
    def nearest(c: Rgb, count: int) -> int;
    def index_of(c: Rgb) -> int;
    def indices(picture: Picture, glow: list[float] = [], clear_index: int = 255) -> bytes;
    def picture_of(indices: bytes, w: int, h: int) -> Picture;
}

def quake_palette -> Palette;
def quake2_palette -> Palette;
def quake_colormap(palette: Palette) -> bytes;
