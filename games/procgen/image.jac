obj Rgb {
    has r: float = 0.0,
        g: float = 0.0,
        b: float = 0.0;

    def scaled(k: float) -> Rgb;

    def mixed(other: Rgb, t: float) -> Rgb;
}

def hex_rgb(text: str) -> Rgb;

obj Picture {
    has w: int,
        h: int,
        r: list[float] = [],
        g: list[float] = [],
        b: list[float] = [],
        a: list[float] = [];

    def postinit;

    def colour(i: int) -> Rgb;

    def put(i: int, c: Rgb);
    def rgba -> bytes;
    def rgb_bytes -> bytes;
}

def channel_byte(value: float) -> int;
def filled(w: int, h: int, c: Rgb) -> Picture;
def along(ramp: list[Rgb], t: float) -> Rgb;
def ramped(source: Field, ramp: list[Rgb]) -> Picture;
def masked(under: Picture, top: Picture, mask: Field) -> Picture;
def lit(source: Picture, light: Field, strength: float = 1.0) -> Picture;
def stained(source: Picture, amount: Field, tint: Rgb, strength: float = 1.0) -> Picture;
def resized(source: Picture, w: int, h: int) -> Picture;
def enlarged(source: Picture, w: int, h: int) -> Picture;
def graded(source: Picture, tone: list[float], strength: float = 0.8) -> Picture;
def glowed(source: Picture, luma: float, saturation: float) -> Picture;
