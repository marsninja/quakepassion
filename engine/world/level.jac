import os;
import math;

node Split {
    has normal: Vec3,
        distance: float,
        first_face: int = 0,
        face_count: int = 0;
}

edge Front: Split --> Split | BspArea {}

edge Back: Split --> Split | BspArea {}

walker Locate {
    has eye: Vec3,
        result: int = 0,
        remaining: int = 65536;

    can split with Split entry;

    can leaf with BspArea entry;
}

walker TraceLightPoint {
    has start: Vec3,
        end: Vec3,
        faces: list[Face] = [],
        spot: LightSpot = LightSpot(),
        struck: bool = False,
        remaining: int = 4096;

    can split with Split entry;
}

obj BspLightPoint(LightPointSource) {
    has head: Split | None = None;

    def trace(point: Vec3) -> LightSpot;
}

walker BoxSurfaces {
    has mins: Vec3,
        maxs: Vec3,
        faces: list[int] = [],
        seen: set[int] = set();

    can split with Split entry;

    can leaf with BspArea entry;
}

walker BoxLeaves {
    has mins: Vec3,
        maxs: Vec3,
        leaves: list[BspArea] = [];

    can split with Split entry;

    can leaf with BspArea entry;
}

obj BspAreaProbe(AreaProbe) {
    has head: Split | None = None;

    def touching(mins: Vec3, maxs: Vec3) -> list[MapArea];
}

node BspMarkSurfaces(MarkSurfaces) {
    has head: Split | None = None,
        faces: list[Face] = [],
        textures: list[Texture] = [];

    def fragments(points: list[Vec3], projection: Vec3) -> list[list[Vec3]];
}

def mark_plane_crosses(normal: Vec3, distance: float, mins: Vec3, maxs: Vec3) -> bool;
def chop_behind_plane(
    points: list[Vec3], normal: Vec3, distance: float, epsilon: float
) -> list[Vec3];

walker CollectFaces {
    has targets: list[BspArea] = [],
        faces: list[int] = [],
        seen: set[int] = set();

    can start with World entry;

    can collect with BspArea entry;
}

glob Q1_SERVER_START: float = 1.2;

obj Level {
    has lighting: Lighting = Lighting(),
        clock: float = 0.0,
        asset_manifest: str = "",
        briefing: str = "",
        completion: Signal = Signal();

    has active: bool = False,
        skill: int = 1,
        collision: CollisionMap = CollisionMap(),
        triggers: list[CollisionMap] = [],
        movement: MovementProfile = MovementProfile(),
        name: str = "",
        bsp: Bsp = Bsp(),
        source_entities: list[MapEntity] = [],
        brush_faces: list[int] = [],
        palette: bytes = b"",
        areas: list[BspArea] = [],
        splits: list[Split] = [],
        liquids: LiquidSpace = LiquidSpace(),
        visible_leaf: int = -2,
        visible_game: str = "",
        visible_culling: bool = False,
        visible_faces: list[int] = [],
        visible_recent: dict[int, list[int]] = {},
        area_map: AreaMap | None = None,
        area_portals: bool = False,
        visible_revision: int = -1,
        surface_stages: dict[int, list[ModelStage]] = {},
        surface_deforms: dict[int, list[Deform]] = {},
        sky_clouds: list[ModelStage] = [],
        cloud_height: float = 128.0,
        sky_rotate: float = 0.0,
        sky_axis: Vec3 = Vec3(),
        sky_textures: list[int] = [],
        sky_layer_texture: int = -1,
        portal_ranges: dict[int, float] = {},
        flare_image: Texture | None = None;

    def locate(eye: Vec3) -> int;

    def liquid_at(point: Vec3) -> int;
    def sample_liquid(point: Vec3) -> LiquidSample;
    def liquid_probe -> LiquidProbe;
    def immersion(eye: Vec3, eye_height: float = -1.0) -> Immersion;
    def hearable(eye: Vec3) -> set[int];
    def cluster_reaches(cluster: int, other: int, hearable: bool = False) -> bool;
    def view_clusters(eye: Vec3, spread: float = 0.0) -> list[int];

    def visible(world: World, eye: Vec3, culling: bool) -> list[int];
}

obj LeafLiquids(LiquidProbe) {
    has level: Level;

    def kind_at(point: Vec3) -> int;
}

def asset(paks: list[PakArchive], name: str, directory: str = "") -> bytes;
def load_level(
    world: World,
    directory: str,
    map_name: str,
    game: str = "q1",
    skill: int = 1,
    subdivisions: float = 4.0,
    entities: str = "",
) -> Level;

def prepare_level(world: World, level: Level);

def spawn_player(level: Level, spawnpoint: str = "", returning: bool = False) -> Player;
