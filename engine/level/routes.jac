def graph_aas(atlas: LevelGraph, tree_from: Aas | None = None) -> Aas;
def graph_from_aas(aas: Aas, level: Level) -> LevelGraph;
def route_time(mesh: NavMesh, origin: Vec3, goal: Vec3) -> int;

obj Leg {
    has start: Vec3,
        finish: Vec3,
        kind: int,
        time: int;
}

walker Descend {
    has times: list[int],
        goal: int,
        allowed: int = TFL_DEFAULT,
        legs: list[Leg] = [],
        lost: bool = False;

    can leave with NavArea entry;

    can cross with Passage entry;
}

def route_legs(mesh: NavMesh, origin: Vec3, goal: Vec3) -> list[Leg] | None;
def route_corners(origin: Vec3, legs: list[Leg], goal: Vec3) -> list[Vec3];
def legs_count(legs: list[Leg]) -> list[int];
