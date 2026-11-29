import math;
import struct;

obj Texture {
    has name: str = "missing",
        width: int = 16,
        height: int = 16,
        pixels: bytes = b"",
        rgba: bytes = b"",
        encoded: bytes = b"",
        extension: str = "",
        contents: int = 0,
        flags: int = 0,
        alpha_test: int = 0,
        additive: bool = False,
        two_sided: bool = False,
        fullbright: bool = False;
}

def sniffed_extension(extension: str, data: bytes) -> str;

obj TexInfo {
    has s: Vec3,
        t: Vec3,
        soff: float,
        toff: float,
        texture: int,
        flags: int;
}

obj Face {
    has emission: bool = False,
        moving_light: bool = False,
        texinfo: TexInfo | None = None,
        tiled: bool = False,
        motion: Vec3 = Vec3(),
        turn: Basis | None = None,
        pivot: Vec3 = Vec3(),
        vertices: list[Vec3] = [],
        uv: list[float] = [],
        light_uv: list[float] = [],
        indices: list[int] = [],
        colors: list[int] = [],
        planar: bool = True,
        patch: bool = False,
        patch_width: int = 0,
        patch_height: int = 0,
        patch_points: list[Vec3] = [],
        grid_width: int = 0,
        grid_height: int = 0,
        width_errors: list[float] = [],
        height_errors: list[float] = [],
        lod_origin: Vec3 = Vec3(),
        lod_radius: float = 0.0,
        normals: list[Vec3] = [],
        alpha_test: int = 0,
        additive: bool = False,
        two_sided: bool = False,
        hidden: bool = False,
        texture: int = 0,
        light_offset: int = -1,
        light_width: int = 0,
        light_height: int = 0,
        light_s: int = 0,
        light_t: int = 0,
        styles: list[int] = [],
        normal: Vec3 = Vec3(),
        plane_dist: float = 0.0,
        warp: bool = False,
        flowing: bool = False,
        opacity: float = 1.0,
        frame: int = 0,
        fog: int = -1,
        fog_only: bool = False;
}

obj Plane {
    has normal: Vec3,
        distance: float;
}

obj Branch {
    has plane: int,
        front: int,
        back: int,
        first_face: int = 0,
        face_count: int = 0;
}

obj Leaf {
    has contents: int,
        vis_offset: int,
        mins: Vec3,
        maxs: Vec3,
        cluster: int = -1,
        area: int = 0,
        faces: list[int] = [],
        brushes: list[int] = [],
        ambient: list[int] = [];
}

obj Model {
    has head: int,
        first_face: int,
        face_count: int,
        vis_leaf_count: int = 0,
        player_hull: int = -1,
        large_hull: int = -1,
        brushes: list[int] = [],
        mins: Vec3 = Vec3(),
        maxs: Vec3 = Vec3();
}

obj MapEntity {
    has fields: dict[str, str] = {};
}

obj AreaLink {
    has portal: int,
        area: int;
}

obj Brush {
    has planes: list[int] = [],
        contents: int = 0,
        side_flags: list[int] = [];
}

obj FogVolume {
    has shader: str = "",
        mins: Vec3 = Vec3(),
        maxs: Vec3 = Vec3(),
        has_surface: bool = False,
        inward: Vec3 = Vec3(),
        offset: float = 0.0,
        color: Vec3 = Vec3(),
        depth: float = 1.0;
}

obj FlareSurface {
    has face: int,
        origin: Vec3,
        color: Vec3,
        normal: Vec3,
        fog: int = -1;
}

obj Bsp {
    has game: str = "q1",
        light_channels: int = 1,
        clusters: int = 0,
        cluster_bytes: int = 0,
        sky: list[Texture] = [],
        textures: list[Texture] = [],
        texture_next: dict[int, int] = {},
        planes: list[Plane] = [],
        branches: list[Branch] = [],
        clipnodes: list[Branch] = [],
        brushes: list[Brush] = [],
        leaves: list[Leaf] = [],
        faces: list[Face] = [],
        models: list[Model] = [],
        entities: list[MapEntity] = [],
        lighting: bytes = b"",
        visibility: bytes = b"",
        fogs: list[FogVolume] = [],
        flares: list[FlareSurface] = [],
        light_grid: bytes = b"",
        areas: list[list[AreaLink]] = [];
}

def mover_origin(fields: dict[str, str]) -> Vec3;
def model_bounds(bsp: Bsp, model: int, origin: Vec3 | None = None) -> AABB;

def require_range(data: bytes, offset: int, size: int);

def i32_at(data: bytes, p: int) -> int;

def u16_at(data: bytes, p: int) -> int;

def s16_at(data: bytes, p: int) -> int;

def f32_at(data: bytes, p: int) -> float;

def vec_at(data: bytes, p: int) -> Vec3;

def bounds_at(data: bytes, p: int) -> Vec3;

def records(data: bytes, size: int) -> int;

def check_index(index: int, count: int);
def entity_text(entities: list[MapEntity]) -> str;

def parse_entities(text: str) -> list[MapEntity];
def decode_pvs(data: bytes, offset: int, leaf_count: int) -> list[int];
def brush_climbable(contents: int, game: str) -> bool;
def brush_current_bits(contents: int, game: str) -> int;
def current_flow(bits: int) -> Vec3 | None;
