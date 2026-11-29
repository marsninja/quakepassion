import math;

glob PLAY_THINK: float = 0.1,
     PLAY_TURN: float = 9.0,
     PLAY_SIGHT: float = 1500.0,
     PLAY_OFF_PLAN: float = 1.5,
     PLAY_MOVE_SLACK: float = 5.0,
     PLAY_LIFT_SLACK: float = 20.0,
     PLAY_TAKE_TIME: float = 12.0,
     PLAY_REPLANS: int = 6;

node PlanPlayer {
    has level: Level | None = None,
        guide: Guide | None = None,
        solver: Solver | None = None,
        mesh: NavMesh | None = None,
        plan: Plan | None = None,
        steps: list[Step] = [],
        at: int = 0,
        bans: Bans = Bans(),
        begun: dict[str, int] = {},
        route: BotRoute = BotRoute(),
        routed_at: int = -1,
        area: int = 0,
        held: int = -1,
        clock: float = 0.0,
        frames: int = 0,
        think_wait: float = 0.0,
        step_since: float = 0.0,
        tried: dict[str, float] = {},
        been: set[str] = set(),
        back_places: set[int] = set(),
        off_since: float = -1.0,
        stuck_said: str = "",
        replan_wait: float = 0.0,
        enemy: Opponent | None = None,
        travel: TravelResult = TravelResult(),
        view_yaw: float = 100.0,
        blocked_time: float = 0.0,
        ride_held: float = 0.0,
        leap: int = 0,
        leap_started: float = 0.0,
        dead_seen: bool = False,
        deaths: int = 0,
        failures: list[str] = [],
        log_wait: float = 0.0,
        menu_notice: str = "",
        shot_spot: Vec3 | None = None,
        shot_spot_for: str = "",
        wants_death: bool = False,
        shot_every: float = 0.0,
        shot_wait: float = 0.0,
        shot_dir: str = ".jac/shots",
        trace: BotTrace = BotTrace();
    def shot_name(dt: float) -> str;
    def begin_level(world: World, level: Level);
    def area_at(origin: Vec3) -> int;
    def ways_back(world: World, guide: Guide) -> set[int];
    def replan(area: int, held: int, origin: Vec3, why: str);
    def fail(step: Step, why: str);
    def final_place -> int;
    def current -> Step | None;
    def follow_area(area: int);

    def go_to(index: int);
    def begin_step;
    def allowed(step: Step) -> float;
    def route_moves -> bool;
    def saving_shots(player: Player, state: CombatState) -> bool;
    def shooting_spot(level: Level, target: Vec3, solid: AABB | None, origin: Vec3) -> Vec3 | None;
    def rising_under(world: World, level: Level, origin: Vec3) -> Door | None;
    def spot_enemy(world: World, level: Level, eye: Vec3) -> Opponent | None;
    def leap_over(level: Level, player: Player, origin: Vec3) -> Intent | None;
    def hunt(world: World, level: Level, player: Player, origin: Vec3, dt: float, intent: Intent);

    def drive(world: World, level: Level, player: Player, state: CombatState, dt: float) -> Intent;
}

def step_words(step: Step) -> str;

def point_words(point: Vec3) -> str;
def travel_words(kind: int) -> str;
def play_move(yaw: float, way: Vec3, share: float = 1.0, rise: float = 0.0) -> Vec3;
def play_hazard(level: Level, origin: Vec3, way: Vec3) -> bool;
def play_inside(point: Vec3, box: AABB, room: float) -> bool;
def play_turn(a: float, b: float) -> float;
def play_weapon(player: Player, state: CombatState, distance: float, wet: bool) -> int;
def exit_boxes(world: World, portal: LevelExit) -> list[AABB];
def shot_target(world: World, player: Player, step: DoStep) -> tuple[AABB, int] | None;
def ammo_near(world: World, player: Player, state: CombatState, origin: Vec3) -> Vec3 | None;
def kill_target(world: World, player: Player, step: DoStep) -> Opponent | None;

walker Act {
    has bot: PlanPlayer,
        world: World,
        level: Level,
        player: Player,
        state: CombatState,
        origin: Vec3,
        dt: float,
        intent: Intent = Intent(),
        aim: Vec3 | None = None,
        prey: Opponent | None = None;

    can move with MoveStep entry;

    can take with DoStep entry;
    def chase(point: Vec3);
    def head(heading: Vec3, share: float);
    def walk_to(point: Vec3, share: float);
}
