import math;

obj Frame {
    has at: Vec3 = Vec3(),
        x: Vec3 = Vec3(x=1.0),
        y: Vec3 = Vec3(y=1.0),
        z: Vec3 = Vec3(z=1.0);

    def place(local: Vec3) -> Vec3;
}

def frame_along(at: Vec3, toward: Vec3) -> Frame;

obj Tile {
    has u: float = 0.0,
        v: float = 0.0,
        w: float = 1.0,
        h: float = 1.0;

    def uv(s: float, t: float) -> tuple[float, float];
}

def grid_tile(index: int, columns: int, rows: int) -> Tile;

obj Shaper {
    has points: list[Vec3] = [],
        corners: list[int] = [],
        uvs: list[float] = [];

    def point(at: Vec3, tile: Tile, s: float, t: float) -> int;

    def triangle(a: int, b: int, c: int);
    def quad(a: int, b: int, c: int, d: int);

    def mesh -> Mesh;
    def box(frame: Frame, size: Vec3, tile: Tile);
    def lathe(
        frame: Frame,
        profile: list[tuple[float, float]],
        segments: int,
        tile: Tile,
        squash: float = 1.0,
    );
    def tube(frame: Frame, length: float, r0: float, r1: float, segments: int, tile: Tile);
    def ball(
        frame: Frame,
        radii: Vec3,
        rings: int,
        segments: int,
        tile: Tile,
        roughness: float = 0.0,
        seed: int = 0,
    );
    def ring(frame: Frame, major: float, minor: float, segments: int, sides: int, tile: Tile);
    def slab(frame: Frame, outline: list[tuple[float, float]], depth: float, tile: Tile);
}
