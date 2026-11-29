import math;

obj BrushOccluder(Occluder) {
    has brushes: list[list[Side]] = [],
        lows: list[Vec3] = [],
        highs: list[Vec3] = [],
        cell: float = 128.0,
        buckets: dict[int, list[int]] = {},
        stamps: list[int] = [],
        tick: int = 0;

    def bucket_key(ix: int, iy: int, iz: int) -> int;

    def add(sides: list[Side]);
    def holds(point: Vec3) -> bool;

    def visibility(point: Vec3, target: Vec3) -> float;
}

def:priv lamp_color(words: str) -> Vec3;
def lamp_level(item: Item) -> float;
def scene_lamps(scene: Scene) -> list[Lamp];
def scene_linear(scene: Scene) -> bool;
def lamp_cone(scene: Scene, item: Item) -> Cone | None;
def scene_cones(scene: Scene) -> list[Cone | None];
def lamps_at(
    point: Vec3, lamps: list[Lamp], dims: list[Lamp], cones: list[Cone | None]
) -> list[Lamp];
def scene_floor(scene: Scene) -> float;
def lamp_style(item: Item, switches: dict[str, int]) -> int;

obj Patch {
    has face: int,
        spot: Vec3,
        normal: Vec3,
        area: float,
        column: int,
        row: int,
        out: Vec3 = Vec3(),
        gathered: Vec3 = Vec3();
}

def texture_albedo(texture: Texture) -> Vec3;

obj LightJob {
    has made: LiveLevel,
        lamps: list[Lamp] = [],
        dims: list[Lamp] = [],
        cones: list[Cone | None] = [],
        spotted: bool = False,
        lamp_styles: list[int] = [],
        occluder: BrushOccluder = BrushOccluder(),
        least: float = 0.25,
        luxel: float = 16.0,
        frames: list[list[Vec3]] = [],
        sizes: list[list[float]] = [],
        pixels: bytearray = bytearray(),
        offset: int = 0,
        next_face: int = 0,
        first: int = 0,
        last: int = 0,
        total: int = 0,
        phase: str = "direct",
        dims_of: list[list[int]] = [],
        steady: list[list[float]] = [],
        styled: list[dict[int, list[float]]] = [],
        bouncing: bool = True,
        patch_size: float = 64.0,
        patches: list[Patch] = [],
        face_patches: list[list[int]] = [],
        patch_grids: list[list[int]] = [],
        emission: dict[int, Vec3] = {},
        albedo: dict[int, Vec3] = {},
        next_patch: int = 0,
        rays: int = 0,
        ray_budget: int = 300000,
        grid_size: Vec3 = Vec3(x=64.0, y=64.0, z=128.0),
        grid_points: list[Vec3] = [],
        grid: bytearray = bytearray(),
        next_point: int = 0,
        said: float = 0.0,
        lamp_cell: float = 256.0,
        lamp_buckets: dict[int, list[int]] = {},
        patch_buckets: dict[int, list[int]] = {},
        bounce_reach: float = 512.0;

    def light_key(ix: int, iy: int, iz: int) -> int;
    def bucket_lamps;
    def lamps_near(point: Vec3) -> list[int];
    def lit_by(point: Vec3, style: int = 0) -> list[Lamp];
    def face_lamps(index: int) -> list[int];
    def lit_among(point: Vec3, style: int, candidates: list[int]) -> list[Lamp];
    def share -> float;

    def finished -> bool;
    def step(limit: int) -> bool;
    def work_steps(faces: int) -> Iterator[str];
    def style_near(index: int, style: int) -> bool;
    def sample_point(index: int, x: int, y: int, across: int, down: int) -> Vec3;
    def light_face(index: int);
    def lay_patches;
    def lay_patch_steps -> Iterator[str];
    def gather(index: int);
    def lay_grid;
    def light_point(index: int);
    def bounced(at: int, x: int, y: int) -> Vec3;
    def finish -> int;
    def finish_steps -> Iterator[str];
}

def:priv face_glow(scene: Scene, made: LiveLevel) -> dict[int, Vec3];
def light_job(scene: Scene, made: LiveLevel, luxel: float = 16.0, budget: int = 400000) -> LightJob
    | None;

obj Lighting {
    has job: LightJob | None = None;
}

def light_job_steps(
    scene: Scene, made: LiveLevel, luxel: float, budget: int, held: Lighting
) -> Iterator[str];
def bake_light(scene: Scene, made: LiveLevel, luxel: float = 16.0, budget: int = 400000) -> int;
