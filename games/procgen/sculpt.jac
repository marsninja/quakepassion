import math;

node Prim {
    has kind: str = "ellipsoid",
        material: str = "steel",
        at: Vec3 = Vec3(),
        to: Vec3 = Vec3(),
        x: Vec3 = Vec3(x=1.0),
        y: Vec3 = Vec3(y=1.0),
        z: Vec3 = Vec3(z=1.0),
        size: Vec3 = Vec3(x=0.1, y=0.1, z=0.1),
        r1: float = 0.05,
        r2: float = 0.05,
        round: float = 0.0,
        blend: float = 0.02,
        bumps: float = 0.0,
        carve: bool = False,
        owner: int = 0,
        lo: Vec3 = Vec3(),
        hi: Vec3 = Vec3();
    def bound;

    def holds(p: Vec3) -> bool;
    def distance(p: Vec3) -> float;
}

def turned_axes(x: Vec3, y: Vec3, z: Vec3, roll: float, pitch: float, yaw: float) -> list[Vec3];
def smooth_min(a: float, b: float, k: float) -> float;

obj SculptMesh {
    has points: list[Vec3] = [],
        corners: list[int] = [],
        materials: list[str] = [],
        tiles: list[float] = [],
        facings: list[Vec3] = [],
        holders: list[int] = [],
        shares: list[float] = [];
}

obj Sculpture {
    has prims: list[Prim] = [],
        seed: int = 1;
    def distance(p: Vec3) -> float;
    def facing(p: Vec3, step: float) -> Vec3;
    def mesh(budget: int, cells: int = 44) -> SculptMesh;
    def thicken(least: float);
    def nets(lo: Vec3, hi: Vec3, count: int) -> SculptMesh;
    def face(
        made: SculptMesh,
        values: list[float],
        cell_point: list[int],
        nx: int,
        ny: int,
        i: int,
        j: int,
        k: int,
        axis: int,
    );
    def dress(made: SculptMesh, cell: float);
}
