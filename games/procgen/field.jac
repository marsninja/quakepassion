import math;

obj Field {
    has w: int,
        h: int,
        v: list[float] = [];

    def postinit;
    def at(x: int, y: int) -> float;

    def put(x: int, y: int, value: float);
    def sample(x: float, y: float) -> float;
}

def flat(w: int, h: int, value: float = 0.0) -> Field;
def lattice(seed: int, x: int, y: int) -> float;

def:priv smooth(t: float) -> float;
def value_noise(w: int, h: int, cx: int, cy: int, seed: int) -> Field;
def fbm(w: int, h: int, cells: int, octaves: int, keep: float, seed: int) -> Field;

obj Cells {
    has near: Field,
        next: Field,
        cell: list[int] = [];
}

def worley(w: int, h: int, count: int, seed: int) -> Cells;

obj Courses {
    has height: Field,
        brick: list[int] = [];
}

def bricks(
    w: int, h: int, rows: int, cols: int, mortar: float, bevel: float, shift: float = 0.5
) -> Courses;
def panels(w: int, h: int, nx: int, ny: int, seam: float, bevel: float) -> Courses;
def rivets(w: int, h: int, nx: int, ny: int, radius: float, inset: float = 0.5) -> Field;
def stripes(w: int, h: int, count: int, across: bool = True) -> Field;
def warp(source: Field, dx: Field, dy: Field, amount: float) -> Field;
def blur(source: Field, radius: int) -> Field;
def shade(height: Field, depth: float) -> Field;
def creases(height: Field, radius: int) -> Field;
def normalized(source: Field) -> Field;
def levels(source: Field, low: float, high: float) -> Field;
def combine(a: Field, b: Field, mode: str, amount: float = 0.5) -> Field;
def streaks(w: int, h: int, cells: int, stretch: int, seed: int) -> Field;
def lattice3(seed: int, x: int, y: int, z: int) -> float;
def noise3(x: float, y: float, z: float, seed: int) -> float;
def fbm3(x: float, y: float, z: float, octaves: int, keep: float, seed: int) -> float;
