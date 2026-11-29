import math;

glob CELL: float = 32.0,
     LIFT: float = 16.0;

obj CellBox {
    has x0: int,
        y0: int,
        z0: int,
        x1: int,
        y1: int,
        z1: int,
        owner: int = 0;
    def low -> Vec3;
    def high -> Vec3;
}

obj Massing {
    has nx: int,
        ny: int,
        nz: int,
        owner: list[int] = [];

    def postinit;

    def inside(x: int, y: int, z: int) -> bool;

    def at(x: int, y: int, z: int) -> int;

    def air(x: int, y: int, z: int) -> bool;

    def put(x: int, y: int, z: int, value: int);
    def carve(x0: int, y0: int, z0: int, x1: int, y1: int, z1: int, space: int);
    def fill(x0: int, y0: int, z0: int, x1: int, y1: int, z1: int);
    def solid_box(x0: int, y0: int, z0: int, x1: int, y1: int, z1: int) -> bool;
    def facing(x: int, y: int, z: int) -> int;
    def shell -> list[CellBox];
    def headroom(x: int, y: int, z: int) -> int;
    def standing(x: int, y: int, z: int) -> bool;
}

def cell_floor(x: int, y: int, z: int) -> Vec3;
def floor_reached(
    mass: Massing, x: int, y: int, z: int, links: list[list[int]] = []
) -> dict[int, bool];
def shell_steps(mass: Massing, boxes: list[CellBox]) -> Iterator[str];
