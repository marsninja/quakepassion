import math;
import os;
import time;

glob EXTRACT_JUMP_REACH: float = 48.0;

glob EXTRACT_TRAIN_REACH: float = 64.0;

obj ReadOptions {
    has sims: bool = True,
        entities: bool = True;
}

def run_body(
    collision: CollisionMap,
    profile: MovementProfile,
    origin: Vec3,
    direction: Vec3,
    takeoff: Vec3 | None,
    run_up: float,
    tick: float = 1.0 / 120.0,
) -> Vec3 | None;
def profile_jump(profile: MovementProfile) -> float;
def arc_landing(collision: CollisionMap, origin: Vec3, velocity: Vec3, gravity: float) -> Vec3
    | None;
def walks_into(aas: Aas, into: int, target: int) -> bool;
def read_level_graph(
    world: World, level: Level, build: NavBuild | None = None, options: ReadOptions | None = None
) -> LevelGraph;
def place_at_height(places: list[Place], point: Vec3) -> int;
def hand_missing_keys(atlas: LevelGraph, places: list[Place]);
def sound_places(level: Level, places: list[Place]);
def level_sky(level: Level, point: Vec3) -> bool;
def segment_meets(a: Vec3, b: Vec3, box: AABB) -> bool;
def shut_box(world: World, level: Level, model: int) -> AABB | None;
def body_inside(place: Place, box: AABB) -> bool;
def body_in_mover(collision: CollisionMap, hulls: list[int], place: Place) -> bool;
def opener_places_of(
    objective: Objective, collision: CollisionMap, mesh: NavMesh, places: list[Place]
) -> list[Place];
def objective_what(objective: Objective) -> str;
def read_gates(atlas: LevelGraph, world: World, level: Level, mesh: NavMesh, places: list[Place]);
def read_bridges(
    atlas: LevelGraph,
    world: World,
    level: Level,
    mesh: NavMesh,
    places: list[Place],
    models: list[int],
);
def shot_through_gates(atlas: LevelGraph, level: Level);

obj TrainLeg {
    has box: AABB,
        low: float,
        high: float;
}

def train_legs(train: Train) -> list[TrainLeg];
def train_rider(collision: CollisionMap, hulls: list[int], place: Place, leg: TrainLeg) -> bool;
def read_trains(atlas: LevelGraph, world: World, level: Level, mesh: NavMesh, places: list[Place]);
def add_counter_input(
    atlas: LevelGraph,
    objective: Objective,
    hits: dict[str, list[str]],
    what: str,
    done_from: list[Place],
) -> list[str];
def standing_on(place: Place, box: AABB) -> bool;
def share_openers(atlas: LevelGraph, level: Level);
def opened_with(objective: Objective) -> list[str];
def objective_hit(objective: Objective) -> str;
def counter_hits(objectives: list[Objective]) -> dict[str, list[str]];
def exit_place_to(place: Place, portal: LevelExit);
def within_reach(place: Place, objective: Objective) -> bool;
def read_exits(atlas: LevelGraph, world: World, level: Level, mesh: NavMesh, places: list[Place]);
def ridden_places(atlas: LevelGraph, box: AABB, places: list[Place]) -> list[Place];
def read_things(atlas: LevelGraph, world: World, level: Level, mesh: NavMesh, places: list[Place]);
