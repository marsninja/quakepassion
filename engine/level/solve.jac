glob SOLVE_TOKEN_COST: float = 4000.0,
     SOLVE_MAYBE_SCALE: float = 3.0,
     SOLVE_DEADLY_COST: float = 20000.0,
     SOLVE_SEARCH: int = 400000;

node Step {
    has area: int;
}

node MoveStep(Step) {
    has to: int,
        kind: int,
        model: int = 0,
        start: Vec3 = Vec3(),
        finish: Vec3 = Vec3(),
        time: int = 0,
        must: bool = True;
}

node DoStep(Step) {
    has kind: str,
        token: str,
        point: Vec3 = Vec3(),
        what: str = "";
}

node Plan {
    has area: int,
        held: int,
        found: bool = False,
        to_exit: bool = False,
        reason: str = "";
    def steps -> list[Step];
}

edge First: Plan --> Step {}

edge Then: Step --> Step {}

obj Bans {
    has moves: dict[str, float] = {},
        takes: dict[str, float] = {},
        now: float = 0.0;

    def move_banned(area: int, move: Move) -> bool;

    def take_banned(area: int, token: str) -> bool;

    def ban_move(step: MoveStep, until: float = 1.0e18);

    def ban_take(step: DoStep, until: float = 1.0e18);
}

obj Solver {
    has atlas: LevelGraph,
        view: Search | None = None,
        span: int = 1,
        by_area: dict[int, Place] = {},
        falls: bool = True;

    def prepare;
    def gives(area: int, held: int, bans: Bans) -> int;
    def solve(
        area: int, held: int, origin: Vec3, bans: Bans = Bans(), passed_over: set[int] = set()
    ) -> Plan;
    def begin(
        area: int, held: int, origin: Vec3, bans: Bans = Bans(), passed_over: set[int] = set()
    ) -> SolveJob;
    def takes(gained: int, area: int, near: Vec3) -> list[DoStep];
    def token_bit(token: str) -> int;
    def held_words(held: int) -> str;
}

obj SolveJob {
    has solver: Solver,
        plan: Plan,
        origin: Vec3,
        bans: Bans,
        passed_over: set[int],
        begun: int = 0,
        cost: dict[int, float] = {},
        came: dict[int, int] = {},
        came_by: dict[int, int] = {},
        heap: list[list[float]] = [],
        done: dict[int, bool] = {},
        goal: int = -1,
        nearest_gain: int = -1,
        popped: int = 0,
        finished: bool = False;
    def run(states: int = 0) -> bool;
    def lay_out;
}

def solve_link(plan: Plan, last: Step | None, step: Step) -> Step;
def solve_heap_push(heap: list[list[float]], item: list[float]);
def solve_heap_pop(heap: list[list[float]]) -> list[float];
