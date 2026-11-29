import math;

glob AVOID_MINIMUM_TIME: float = 10.0,
     AVOID_DEFAULT_TIME: float = 30.0,
     AVOID_DROPPED_TIME: float = 10.0,
     TRAVELTIME_SCALE: float = 0.01,
     DROPPED_WEIGHT: float = 1000.0,
     DROPPED_TIMEOUT: float = 30.0;

glob GFL_ITEM: int = 1,
     GFL_ROAM: int = 2,
     GFL_DROPPED: int = 4,
     GFL_AIR: int = 128;

glob AREACONTENTS_JUMPPAD_AREA: int = 128;

node LevelItem {
    has number: int,
        info: ItemInfo,
        pickup: Pickup,
        origin: Vec3,
        goal_area: int = 0,
        goal_origin: Vec3 = Vec3(),
        linked: bool = False,
        timeout: float = 0.0;
}

node BotItems {
    has infos: list[ItemInfo] = [],
        clock: float = 0.0,
        serial: int = -1,
        next_number: int = 1;

    def info_for(classname: str) -> ItemInfo | None;
}

edge HasBotItems: World --> BotItems {}

edge HasLevelItem: BotItems --> LevelItem {}

node CampSpot {
    has origin: Vec3,
        area: int,
        name: str = "",
        range: float = 0.0,
        weight: float = 0.0,
        hold: float = 0.0,
        random: float = 0.0;
}

edge HasCampSpot: BotItems --> CampSpot {}

def init_camp_spots(items: BotItems, mesh: NavMesh, entities: list[MapEntity]) -> int;

walker NearestCampSpot {
    has mesh: NavMesh,
        area: int,
        origin: Vec3,
        best: CampSpot | None = None,
        best_time: int = 99999;

    can survey with BotItems entry;

    can rate with CampSpot entry;
}

def bot_items(world: World) -> BotItems | None;

obj BotGoal {
    has origin: Vec3,
        area: int,
        mins: Vec3 = Vec3(x=-8.0, y=-8.0, z=-8.0),
        maxs: Vec3 = Vec3(x=8.0, y=8.0, z=8.0),
        number: int = 0,
        flags: int = 0,
        item: LevelItem | None = None;
}

obj GoalState {
    has stack: list[BotGoal] = [],
        avoid: dict[int, float] = {},
        last_area: int = 0;

    def top -> BotGoal | None;
    def second -> BotGoal | None;

    def push(goal: BotGoal);

    def pop;

    def empty;
    def avoid_time(number: int, now: float) -> float;
    def add_avoid(number: int, seconds: float, now: float);
    def reset_avoid;
}

def item_avoid_time(item: LevelItem) -> float;
def item_goal(item: LevelItem) -> BotGoal;
def resting_goal_area(mesh: NavMesh, collision: CollisionMap, origin: Vec3) -> tuple[int, Vec3];
def floating_item(collision: CollisionMap, info: ItemInfo, origin: Vec3) -> bool;
def add_level_item(
    items: BotItems, pickup: Pickup, mesh: NavMesh, collision: CollisionMap, pad_area: int
) -> LevelItem | None;

walker UpdateLevelItems {
    has mesh: NavMesh,
        collision: CollisionMap,
        dt: float,
        known: list[Pickup] = [],
        world: World | None = None;

    can update with BotItems entry;
}

walker ChooseItemGoal {
    has weights: WeightConfig,
        numbers: dict[str, int],
        inventory: list[int],
        dice: WeightDice,
        goals: GoalState,
        mesh: NavMesh,
        origin: Vec3,
        area: int,
        flags: int,
        now: float,
        max_time: float = 0.0,
        ltg: BotGoal | None = None,
        ltg_time: int = 99999,
        best: LevelItem | None = None,
        best_weight: float = 0.0,
        exits: list[Passage] = [];

    can survey with BotItems entry;

    can rate with LevelItem entry;
}

def choose_item_goal(
    items: BotItems,
    weights: WeightConfig,
    numbers: dict[str, int],
    inventory: list[int],
    dice: WeightDice,
    goals: GoalState,
    mesh: NavMesh,
    origin: Vec3,
    flags: int,
    max_time: float = 0.0,
    ltg: BotGoal | None = None,
) -> bool;
def touching_goal(origin: Vec3, goal: BotGoal) -> bool;
def reached_goal(
    goal: BotGoal,
    goals: GoalState,
    origin: Vec3,
    eye: Vec3,
    area: int,
    swimming: bool,
    collision: CollisionMap,
    now: float,
    air_time: float = -1000.0,
) -> bool;
def air_goal(collision: CollisionMap, liquids: LiquidSpace, mesh: NavMesh, origin: Vec3) -> BotGoal
    | None;
def jump_pad_area(
    collision: CollisionMap, info: ItemInfo, origin: Vec3, pads: list[tuple[Vec3, Vec3, int]]
) -> int;
