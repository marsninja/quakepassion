import math;

glob TRAVEL_JUMP_SPEED: float = 270.0,
     TRAVEL_MAX_BARRIER: float = 32.0,
     TRAVEL_MAX_STEP: float = 18.0;

obj TravelPhysics {
    has gravity: float = 800.0;
}

glob _travel: TravelPhysics = TravelPhysics();

def set_travel_gravity(gravity: float);

obj TravelResult {
    has direction: Vec3 = Vec3(),
        speed: float = 400.0,
        jump: bool = False,
        attack: bool = False,
        weapon: str = "",
        view_set: bool = False,
        yaw: float = 0.0,
        pitch: float = 0.0,
        waiting: bool = False,
        air_control: bool = False,
        failure: bool = False,
        crouch: bool = False,
        blocked: bool = False,
        block_model: int = 0,
        on_top: bool = False,
        in_solid: bool = False;
    def speed_scale -> float;
}

def reachability_time(kind: int) -> float;
def special_travel(kind: int) -> bool;
def flat_toward(origin: Vec3, point: Vec3) -> tuple[Vec3, float];
def angle_gap(a: float, b: float) -> float;
def yaw_of(direction: Vec3) -> float;
def pitch_of(direction: Vec3) -> float;
def bodies_overlap(origin: Vec3, other: Vec3) -> bool;
def check_blocked(
    collision: CollisionMap, origin: Vec3, direction: Vec3, bodies: list[Vec3], result: TravelResult
);
def gap_distance(
    collision: CollisionMap, origin: Vec3, direction: Vec3, liquids: LiquidProbe | None = None
) -> float;

obj JumpLanding {
    has point: Vec3 = Vec3(),
        velocity: Vec3 = Vec3(),
        frames: int = 30,
        ground: bool = False,
        hurt: bool = False,
        liquid: int = 0;
}

def predict_jump(
    collision: CollisionMap,
    origin: Vec3,
    velocity: Vec3,
    direction: Vec3,
    liquids: LiquidProbe | None = None,
) -> JumpLanding;
def goal_area_speed(distance: float) -> float;
def travel_swim(origin: Vec3, point: Vec3) -> TravelResult;
def view_forward(yaw: float, pitch: float) -> Vec3;
def travel_water_jump(
    origin: Vec3, passage: Passage, roll: float = 0.0, view: Vec3 | None = None
) -> TravelResult;
def finish_water_jump(
    origin: Vec3, passage: Passage, wet: bool, rolls: list[float]
) -> TravelResult;
def air_control(origin: Vec3, velocity: Vec3, goal: Vec3) -> TravelResult | None;
def fall_speed(start: Vec3, finish: Vec3) -> float | None;
def travel_walk_off_ledge(origin: Vec3, passage: Passage) -> TravelResult;
def finish_walk_off_ledge(origin: Vec3, velocity: Vec3, passage: Passage) -> TravelResult;
def finish_jump_pad(origin: Vec3, velocity: Vec3, passage: Passage) -> TravelResult;
def approach_jump_pad(origin: Vec3, velocity: Vec3, passage: Passage) -> TravelResult;
def came_through(mesh: NavMesh, origin: Vec3, velocity: Vec3, area: int) -> bool;
def mover_box(mesh: NavMesh, collision: CollisionMap, model: int) -> AABB | None;
def on_mover(collision: CollisionMap, box: AABB, model: int, origin: Vec3) -> bool;
def mover_bottom_center(box: AABB, passage: Passage) -> Vec3;
def bob_position(box: AABB, axis: int) -> float;
def approach(origin: Vec3, point: Vec3, rate: float, cap: float) -> TravelResult;
def travel_weapon_jump(
    origin: Vec3, passage: Passage, view_yaw: float, view_pitch: float, weapon: str
) -> TravelResult;
def finish_weapon_jump(origin: Vec3, velocity: Vec3, passage: Passage) -> TravelResult;
def travel_ladder(origin: Vec3, passage: Passage) -> TravelResult;

glob BODY_REACH_BELOW: Vec3 = Vec3(x=17.0, y=17.0, z=33.0),
     BODY_REACH_ABOVE: Vec3 = Vec3(x=17.0, y=17.0, z=25.0);
def compass(count: int) -> list[Vec3];
def over_footprint(origin: Vec3, lo: Vec3, hi: Vec3) -> bool;
def soonest_out(
    collision: CollisionMap, origin: Vec3, lo: Vec3, hi: Vec3, ways: list[Vec3], cap: float
) -> Vec3 | None;
def out_of_footprint(
    origin: Vec3, box: AABB, passage: Passage, collision: CollisionMap | None
) -> Vec3;
def board_mover(
    origin: Vec3, passage: Passage, box: AABB, ready: bool, collision: CollisionMap | None = None
) -> TravelResult;
def ride_mover(origin: Vec3, passage: Passage, box: AABB, arrived: bool) -> TravelResult;
def travel_elevator(
    mesh: NavMesh, collision: CollisionMap, origin: Vec3, grounded: bool, passage: Passage
) -> TravelResult;
def travel_funcbob(
    mesh: NavMesh, collision: CollisionMap, origin: Vec3, grounded: bool, passage: Passage
) -> TravelResult;

walker FollowRoute {
    has mesh: NavMesh,
        collision: CollisionMap,
        route: BotRoute,
        eye_height: float,
        clock: float,
        view_yaw: float = 0.0,
        view_pitch: float = 0.0,
        dt: float = 0.0,
        bodies: list[Vec3] = [],
        dice: WeightDice | None = None,
        ducked: bool = False,
        liquids: LiquidProbe | None = None,
        avoid: AvoidReach | None = None,
        result: TravelResult = TravelResult(),
        launch: Vec3 | None = None;
    def on_obstacle(origin: Vec3, standing: int) -> bool;
    def ducks(origin: Vec3) -> bool;
    def heading(move: TravelResult, origin: Vec3, standing: int);
    def crandom -> float;
    def at_takeoff -> bool;
    def jump_due(origin: Vec3) -> bool;

    can travel with Player entry;
}
