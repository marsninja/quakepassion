import math;

glob UNREACHED: int = 1000000000;

glob AVOIDREACH_TIME: float = 6.0,
     AVOIDREACH_TRIES: int = 4;

node NavArea {
    has index: int,
        center: Vec3;
}

node Passage {
    has kind: int,
        start: Vec3,
        finish: Vec3,
        time: int,
        source: int,
        target: int,
        cost: int = 0,
        flags: int = 0,
        model: int = 0,
        axis: int = 2,
        near: float = 0.0,
        far: float = 0.0,
        mover: int = 0;
}

edge Exits: NavArea --> Passage {}

edge Enters: Passage --> NavArea {}

glob AVOID_ALWAYS: int = 1,
     AVOID_DONTBLOCK: int = 2;

obj AvoidSpot {
    has origin: Vec3,
        radius: float,
        kind: int = AVOID_ALWAYS;
}

def line_distance_squared(point: Vec3, a: Vec3, b: Vec3) -> float;
def avoid_spot_type(origin: Vec3, passage: Passage, spots: list[AvoidSpot]) -> int;

obj AvoidReach {
    has passage: Passage | None = None,
        until: float = 0.0,
        tries: int = 0;
    def add(passage: Passage, now: float);
    def avoids(passage: Passage, now: float) -> bool;
    def reset;
    def reset_last;
}

obj TravelJob {
    has goal: int,
        times: list[int],
        flags: int = TFL_DEFAULT,
        closed: set[int] = set(),
        key: int = 0,
        frontier: list[NavArea] = [],
        queued: set[int] = set();
}

glob TABLE_BUDGET: int = 1500;

node NavMesh {
    has aas: Aas,
        areas: list[NavArea] = [],
        tables: dict[int, list[int]] = {},
        recent: list[int] = [],
        jobs: list[TravelJob] = [],
        profiles: list[int] = [],
        mover_bounds: dict[int, AABB] = {},
        disabled: set[int] = set(),
        closures: list[list[int]] = [[]],
        closure: int = 0;
    def enable_area(area: int, enable: bool) -> bool;
    def allows(passage: Passage, flags: int) -> bool;
    def table_key(goal: int, flags: int, open_doors: bool = False) -> int;
    def times_to(goal: int, flags: int = TFL_DEFAULT) -> list[int];
    def times_ready(goal: int, flags: int = TFL_DEFAULT) -> list[int] | None;
    def times_for(goal: int, flags: int = TFL_DEFAULT) -> list[int] | None;
    def times_about(goal: int, flags: int = TFL_DEFAULT) -> list[int] | None;
    def advance_tables(budget: int = TABLE_BUDGET);

    def job_for(goal: int, flags: int = TFL_DEFAULT) -> TravelJob;
    def relax(job: TravelJob, budget: int) -> int;

    def finish(job: TravelJob) -> list[int];
    def locate(origin: Vec3) -> int;
}

edge HasNavMesh: World --> NavMesh {}

def run_time(a: Vec3, b: Vec3) -> int;

walker TravelTimes {
    has times: list[int],
        areas: list[NavArea],
        chunk: list[NavArea],
        queued: set[int],
        allowed: int = TFL_DEFAULT,
        closed: set[int] = set(),
        reached: list[NavArea] = [],
        relaxed: int = 0;

    can start with NavMesh entry;

    can settle with NavArea entry;

    can relax with Passage entry;
}

def bob_ends(face: int, packed: int) -> tuple[int, float, float];
def passage_mover(aas: Aas, reach: AasReach) -> int;
def build_navmesh(world: World, aas: Aas, bsp: Bsp | None = None) -> NavMesh;
def jump_launch(start: Vec3, finish: Vec3) -> Vec3;
def jump_run_start(mesh: NavMesh, area: int, passage: Passage) -> Vec3 | None;

obj BotRoute {
    has points: list[Vec3] = [],
        launches: list[Vec3] = [],
        areas: list[int] = [],
        passages: list[Passage | None] = [],
        found: bool = False,
        pending: bool = False,
        leg_started: float = -1.0,
        jumped: bool = False,
        noted: bool = False,
        gap: float = 0.0,
        gap_checked: float = -1000.0,
        begun: bool = False;

    def add(point: Vec3, area: int, launch: Vec3 = Vec3(), passage: Passage | None = None);
    def advance(clock: float);
    def abandon;
}

def best_exit(
    mesh: NavMesh,
    area: int,
    position: Vec3,
    times: list[int],
    flags: int,
    avoid: AvoidReach | None = None,
    now: float = 0.0,
    came_from: int = 0,
    spots: list[AvoidSpot] = [],
) -> Passage | None;
def predict_mover(
    mesh: NavMesh,
    area: int,
    origin: Vec3,
    goal_area: int,
    flags: int,
    max_areas: int = 100,
    max_time: int = 1000,
) -> int;
def plan_route(
    mesh: NavMesh,
    origin: Vec3,
    goal: Vec3,
    limit: int = 32,
    flags: int = TFL_DEFAULT,
    goal_area: int = 0,
    avoid: AvoidReach | None = None,
    now: float = 0.0,
    spots: list[AvoidSpot] = [],
) -> BotRoute;
def area_travel_time(
    mesh: NavMesh, area: int, origin: Vec3, goal_area: int, flags: int = TFL_DEFAULT
) -> int;
def exits_travel_time(
    mesh: NavMesh,
    area: int,
    exits: list[Passage],
    origin: Vec3,
    goal_area: int,
    flags: int = TFL_DEFAULT,
) -> int;
def reachable(mesh: NavMesh, origin: Vec3, goal: Vec3, flags: int = TFL_DEFAULT) -> bool;
