import math;
def segment_distance(px: float, py: float, x0: float, y0: float, x1: float, y1: float) -> float;
def stroke(into: Field, strokes: list[list[tuple[float, float]]], width: float);
def polygon(into: Field, points: list[tuple[float, float]], value: float = 1.0);
def disc(into: Field, cx: float, cy: float, radius: float, value: float = 1.0);
def box(
    into: Field,
    x0: float,
    y0: float,
    x1: float,
    y1: float,
    rounded: float = 0.0,
    value: float = 1.0,
);
def carved(source: Field, cut: Field) -> Field;

obj Look {
    has ramp: list[Rgb],
        outline: Rgb = Rgb(r=0.06, g=0.05, b=0.04),
        depth: float = 3.0,
        outline_width: int = 1,
        shadow: bool = True,
        soft: int = -1;
}

def cast(mask: Field, look: Look) -> Picture;
def laid_over(under: Picture, top: Picture) -> Picture;
