import math;

obj Mesh {
    has points: list[Vec3] = [],
        corners: list[int] = [],
        uvs: list[float] = [];

    def triangles -> int;
    def triangle(index: int) -> list[Vec3];
    def normal(index: int) -> Vec3;
    def bounds -> list[Vec3];

    def copy -> Mesh;
}

def mesh_volume(mesh: Mesh) -> float;
def open_edges(mesh: Mesh) -> int;
def mesh_faults(mesh: Mesh) -> list[str];
def points_of_faces(mesh: Mesh, faces: list[int]) -> list[int];
def faces_of_points(mesh: Mesh, picks: list[int]) -> list[int];
def faces_toward(mesh: Mesh, sight: Vec3, front: bool = True) -> list[int];
def ray_meets(start: Vec3, along: Vec3, first: Vec3, second: Vec3, third: Vec3) -> float;
def face_under(mesh: Mesh, start: Vec3, along: Vec3, facing: bool = True) -> int;
def point_under(mesh: Mesh, start: Vec3, along: Vec3, slack: float = 0.02) -> int;
def mesh_moved(mesh: Mesh, picks: list[int], delta: Vec3) -> Mesh;
def mesh_turned(mesh: Mesh, picks: list[int], pivot: Vec3, axis: int, degrees: float) -> Mesh;
def mesh_scaled(mesh: Mesh, picks: list[int], pivot: Vec3, factors: Vec3) -> Mesh;
def mesh_mirrored(mesh: Mesh, axis: int, at: float = 0.0) -> Mesh;
def mesh_flipped(mesh: Mesh, faces: list[int]) -> Mesh;
def:priv between(made: Mesh, first: int, second: int, share: float = 0.5) -> int;
def mesh_subdivided(mesh: Mesh, faces: list[int], parts: int, guide: Mesh | None = None) -> Mesh;
def mesh_cut(
    mesh: Mesh, faces: list[int], base: Vec3, normal: Vec3, guide: Mesh | None = None
) -> Mesh;
def mesh_extruded(mesh: Mesh, faces: list[int], distance: float, bulk: bool = False) -> Mesh;
def mesh_pruned(mesh: Mesh) -> Mesh;
def mesh_welded(mesh: Mesh, slack: float = 0.001) -> Mesh;
def mesh_found(mesh: Mesh, faces: bool, index: int) -> str;
