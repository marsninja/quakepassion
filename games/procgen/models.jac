import math;
import struct;

glob MATERIALS: list[str] = [
    "steel",
    "darksteel",
    "brass",
    "wood",
    "flesh",
    "bone",
    "red",
    "blue",
    "green",
    "yellow",
    "glow",
    "glowblue",
    "stone",
    "leather",
    "rubber",
    "white",
];

def tile_of(material: str) -> Tile;

obj ModelFacts {
    has kind: str,
        frame_names: list[str] = [],
        frame_groups: list[tuple[int, int, list[float]]] = [],
        skin_groups: list[tuple[int, int, list[float]]] = [],
        skin_w: int = 64,
        skin_h: int = 64,
        flags: int = 0,
        surfaces: list[str] = [],
        surface_skins: list[list[str]] = [],
        tags: list[str] = [],
        low: Vec3 = Vec3(),
        high: Vec3 = Vec3(x=1.0, y=1.0, z=1.0),
        first_low: Vec3 = Vec3(),
        first_high: Vec3 = Vec3(x=1.0, y=1.0, z=1.0),
        rest_low: Vec3 = Vec3(),
        rest_high: Vec3 = Vec3(x=1.0, y=1.0, z=1.0),
        tag_origins: list[list[Vec3]] = [],
        tag_axes: list[list[list[Vec3]]] = [];
    def tag_track(name: str) -> tuple[list[Vec3], list[list[Vec3]]];
}

def:priv keep_tags(facts: ModelFacts, model: AnimatedModel);
def read_model_facts(data: bytes, kind: str, palette: bytes) -> ModelFacts | None;
def model_family(path: str) -> str;

obj Motion {
    has family: str,
        count: int,
        names: list[str],
        seed: int;
    def step_of(frame: int) -> tuple[str, float];

    def pose(points: list[Vec3], frame: int) -> list[Vec3];
}

def sculpt_shaper(made: SculptMesh) -> tuple[Shaper, list[int]];
def:priv part(
    kind: str, at: Vec3, size: Vec3, material: str, round: float = 0.01, blend: float = 0.012
) -> Prim;
def:priv barrel(
    x0: float, x1: float, y: float, z: float, radius: float, material: str, carve: bool = False
) -> Prim;
def:priv band(x: float, z: float, radius: float, tube: float, material: str) -> Prim;
def sculpt_gun(lower: str, seed: int, held: bool) -> Shaper;
def:priv turned_axes_for(degrees: float) -> list[Vec3];
def build_shape(family: str, lower: str, seed: int) -> Shaper;
def placed_points(points: list[Vec3], low: Vec3, high: Vec3, by_length: bool = False) -> list[Vec3];
def turned_to_fit(points: list[Vec3], low: Vec3, high: Vec3) -> list[Vec3];
def fitted_points(points: list[Vec3], low: Vec3, high: Vec3) -> list[Vec3];
def model_doc(path: str, facts: ModelFacts) -> ModelDoc | None;
def material_atlas(name: str, w: int, h: int, game: str) -> Picture;
def material_tile(material: str, w: int, h: int, seed: int, tint: Rgb) -> Picture;
def normal_index(facing: Vec3) -> int;
def point_facing(points: list[Vec3], corners: list[int]) -> list[Vec3];

def:priv packed_vec(v: Vec3) -> bytes;

def:priv packed_name(name: str, size: int) -> bytes;
def mdl_bytes(doc: ModelDoc, facts: ModelFacts, skins: list[bytes]) -> bytes;
def:priv simple_frame(
    stood: list[Vec3], corners: list[int], low: Vec3, scale: Vec3, name: str
) -> bytes;
def release_doc(doc: ModelDoc);
