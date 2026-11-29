import math;

obj NavRules {
    has cell: float = 16.0,
        step: float = 18.0,
        barrier: float = 40.0,
        drop: float = 320.0,
        speed: float = 320.0,
        jump_speed: float = 270.0,
        water_jump: float = 225.0,
        gravity: float = 800.0,
        reach: int = 12,
        area_cells: int = 8,
        area_rise: float = 24.0;
}

node NavSpot {
    has index: int,
        column: int,
        row: int,
        origin: Vec3,
        liquid: int = 0,
        mover: int = 0,
        area: int = 0,
        ledge: bool = False,
        walks: int = 0,
        expanded: bool = False,
        grounded: bool = True,
        submerged: bool = False,
        pose: int = 1;
}

edge NavStep: NavSpot --> NavSpot {
    has kind: int,
        target: int,
        model: int = 0;
}

obj NavGrid {
    has rules: NavRules,
        collision: CollisionMap,
        level: Level,
        spots: list[NavSpot] = [],
        columns: dict[tuple[int, int], list[int]] = {},
        mover_models: set[int] = set(),
        pose: int = 1,
        region: list[AABB] = [],
        lifted: set[int] = set(),
        traces: int = 0;
    def allowed(point: Vec3) -> bool;

    def column_at(x: float) -> int;

    def middle(column: int, row: int) -> Vec3;

    def sweep(start: Vec3, finish: Vec3) -> Trace;
    def find(column: int, row: int, z: float) -> int;

    def add(column: int, row: int, z: float) -> NavSpot;
    def ground(x: float, y: float, top: float, depth: float) -> float | None;
    def moves(spot: NavSpot, across: int, along: int) -> list[tuple[float, int]];
    def surface_over(point: Vec3) -> float;
    def swims(spot: NavSpot) -> list[float];
    def jump(spot: NavSpot, across: int, along: int, cells: int) -> float | None;
    def jump_span(takeoff: float, landing: float) -> float;
    def arc_clear(a: Vec3, gap: Vec3, run: float, landing: float) -> bool;
}

walker StitchSpots {
    has grid: NavGrid,
        joined: int = 0;

    can stitch with NavSpot entry;
}

walker FloodFloors {
    has grid: NavGrid,
        added: int = 0;

    can expand with NavSpot entry;
}

walker FindJumps {
    has grid: NavGrid,
        fresh: list[NavSpot] = [],
        found: int = 0;

    can leap with NavSpot entry;
}

obj NavBuild {
    has aas: Aas,
        grid: NavGrid | None = None,
        spots: int = 0,
        steps: int = 0,
        jumps: int = 0,
        teleports: int = 0,
        lifts: int = 0,
        resting: int = 0,
        rest_areas: list[int] = [],
        notes: list[str] = [],
        traces: int = 0,
        seeds: int = 0;

    def summary -> str;
}

def:priv nav_secret_doors(world: World) -> list[tuple[Train, Vec3]];

glob NAV_MOVER_REACH_BELOW: Vec3 = Vec3(x=48.0, y=48.0, z=64.0),
     NAV_MOVER_REACH_ABOVE: Vec3 = Vec3(x=48.0, y=48.0, z=96.0),
     NAV_BODY_BELOW: Vec3 = Vec3(x=16.0, y=16.0, z=32.0),
     NAV_BODY_ABOVE: Vec3 = Vec3(x=16.0, y=16.0, z=24.0);
def nav_mover_reach(world: World, level: Level) -> list[AABB];
def nav_in_any(boxes: list[AABB], point: Vec3) -> bool;
def nav_open_shift(door: Door) -> Vec3;

def nav_shut_shift(door: Door) -> Vec3;
def:priv nav_posed_collision(world: World, collision: CollisionMap) -> CollisionMap;
def:priv nav_shut_collision(world: World, collision: CollisionMap) -> CollisionMap;
def:priv nav_seed_height(grid: NavGrid, point: Vec3, depth: float = 256.0) -> float | None;
def:priv nav_seed(grid: NavGrid, point: Vec3, depth: float = 256.0) -> NavSpot | None;
def:priv nav_seed_points(world: World, level: Level) -> list[Vec3];
def:priv nav_nearest_spot(grid: NavGrid, point: Vec3, within: float) -> NavSpot | None;
def:priv nav_teleports(world: World, grid: NavGrid) -> int;
def:priv nav_ladders(grid: NavGrid) -> tuple[list[AABB], list[NavSpot]];
def:priv nav_ladder_steps(grid: NavGrid, ladders: list[AABB]) -> int;
def:priv nav_push_landings(world: World, grid: NavGrid) -> list[tuple[Traversal, Vec3]];
def:priv nav_pushes(grid: NavGrid, landings: list[tuple[Traversal, Vec3]]) -> int;
def:priv nav_lifts(
    world: World, grid: NavGrid, level: Level
) -> tuple[int, list[NavSpot], list[str]];
def:priv nav_mark_movers(world: World, grid: NavGrid, level: Level);
def:priv nav_walk_beside(grid: NavGrid, spot: NavSpot, across: int, along: int) -> NavSpot | None;
def:priv nav_alike(grid: NavGrid, first: NavSpot, other: NavSpot) -> bool;
def:priv nav_group(grid: NavGrid) -> list[list[NavSpot]];

obj NavTree {
    has aas: Aas,
        boxes: list[AABB];

    def plane(axis: int, at: float, front: int, back: int) -> int;

    def low(box: AABB, axis: int) -> float;

    def high(box: AABB, axis: int) -> float;
    def carve(area: int) -> int;

    def build(areas: list[int]) -> int;
}

def:priv nav_step_time(kind: int, start: Vec3, finish: Vec3, rules: NavRules) -> int;
def:priv nav_rest_flood(world: World, grid: NavGrid, level: Level, flood: FloodFloors) -> int;
def compile_navigation(world: World, level: Level, rules: NavRules | None = None) -> NavBuild;
