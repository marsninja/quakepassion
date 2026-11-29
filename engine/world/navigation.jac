import math;
def waypoint_reached(point: Vec3, origin: Vec3, loose: bool) -> bool;

node RoutePoint {
    has pos: Vec3,
        cost: float = 0.0,
        estimate: float = 0.0,
        closed: bool = False,
        launch: Vec3 = Vec3();
}

edge RouteParent: RoutePoint --> RoutePoint {}

walker CollectRoute {
    has points: list[Vec3] = [],
        launches: list[Vec3] = [];

    can collect with RoutePoint entry;
}

def walk_edge(collision: CollisionMap, start: Vec3, finish: Vec3, match_height: bool = True) -> Vec3
    | None;

obj WalkProbe {
    has start: Vec3,
        finish: Vec3,
        match_height: bool = True,
        pos: Vec3 = Vec3(),
        count: int = 0,
        index: int = 0,
        done: bool = False,
        reached: Vec3 | None = None;

    def advance(collision: CollisionMap);
}

node NavigationPoint {
    has pos: Vec3;
}

edge NavigationLink: NavigationPoint --> NavigationPoint {}

obj NavigationConnection {
    has start: Vec3,
        finish: Vec3,
        reached: Vec3 | None = None;
}

obj NavigationGraph {
    has points: dict[str, NavigationPoint] = {},
        connections: dict[str, NavigationConnection] = {},
        source: CollisionMap | None = None,
        revision: int = -1,
        hull_count: int = -1,
        dynamic_hulls: list[int] = [],
        hits: int = 0;

    def key(pos: Vec3) -> str;
    def probe_key(probe: WalkProbe, collision: CollisionMap) -> str;
    def remember(probe: WalkProbe, collision: CollisionMap);
    def refresh(collision: CollisionMap);
}

obj JumpProbe {
    has start: Vec3,
        finish: Vec3,
        pos: Vec3 = Vec3(),
        velocity: Vec3 = Vec3(),
        launch: Vec3 = Vec3(),
        initialized: bool = False,
        done: bool = False,
        reached: Vec3 | None = None,
        steps: int = 0;

    def advance(collision: CollisionMap);
}

obj RouteSearch {
    has start: Vec3,
        finish: Vec3,
        collision: CollisionMap,
        network: NavigationGraph = NavigationGraph(),
        allow_jumps: bool = False,
        jump_probe: JumpProbe | None = None,
        pending_launch: Vec3 = Vec3(),
        budget: int = 96,
        points: list[RoutePoint] = [],
        cells: dict[str, RoutePoint] = {},
        current: RoutePoint | None = None,
        probe: WalkProbe | None = None,
        direction: int = -1,
        expanded: int = 0,
        initialized: bool = False,
        done: bool = False,
        cancelled: bool = False,
        result: list[Vec3] = [],
        launches: list[Vec3] = [];

    def complete(point: RoutePoint);
    def advance;
}

obj RouteQueue {
    has jobs: list[RouteSearch] = [],
        network: NavigationGraph = NavigationGraph(),
        cursor: int = 0,
        last_work: int = 0;

    def advance(budget: int = 12);
}

def ground_route(
    collision: CollisionMap, start: Vec3, finish: Vec3, budget: int = 96
) -> list[Vec3];
