glob GUIDE_LOOK_EVERY: float = 0.25,
     GUIDE_SEARCH: int = 800,
     GUIDE_SEARCH_ASKED: int = 4,
     GUIDE_WAVE_TIME: float = 1.2,
     GUIDE_SPACING: float = 40.0,
     GUIDE_REACH: float = 1600.0,
     GUIDE_CELL: float = 256.0;

glob GUIDE_EXIT_COLOR: int = 0x50FF80,
     GUIDE_KILL_COLOR: int = 0xFF5040,
     GUIDE_DO_COLOR: int = 0xFFA040,
     GUIDE_KEY_COLORS: dict[str, int] = {
         "gold": 0xFFD040,
         "silver": 0xD8E4FF,
         "blue": 0x4A8CFF,
         "red": 0xFF4A4A,
         "green": 0x50E050,
     };

node Guide {
    has atlas: LevelGraph,
        solver: Solver | None = None,
        cells: dict[tuple[int, int], list[Place]] = {},
        bridges: set[int] = set(),
        carried: int = 0,
        trail: list[Vec3] = [],
        route: dict[int, int] = {},
        job: SolveJob | None = None,
        replan: bool = False,
        plan_from: Vec3 = Vec3(),
        goal: Vec3 | None = None,
        goal_kind: str = "",
        goal_what: str = "",
        color: int = GUIDE_EXIT_COLOR,
        area: int = -1,
        held: int = -1,
        look_wait: float = 0.0,
        asked: bool = False,
        asked_seen: bool = False;
    def prepare -> Solver;
    def place_at(origin: Vec3, deepest: float = 256.0) -> int;
    def held_now(world: World, player: Player) -> int;
    def search;
    def lay(made: Plan, origin: Vec3);
    def walk_on(origin: Vec3, area: int);
    def aim(point: Vec3, kind: str, what: str, color: int);
    def next_text -> str;
    def follow(world: World, player: Player, origin: Vec3, dt: float);
}

edge HasGuide: World --> Guide {}

def hit_trigger_fired(world: World, where: str) -> bool;

walker FollowGuide {
    has player: Player,
        origin: Vec3,
        dt: float,
        world: World | None = None;

    can begin with World entry;

    can lead with Guide entry;
}

def guide_level(world: World, atlas: LevelGraph | None);
def guide_crumbs(trail: list[Vec3], origin: Vec3) -> list[Vec3];
def guide_key_words(what: str) -> str;
def guide_color(kind: str, what: str) -> int;
