import math;

glob SCULPT_HALF: float = 16.0,
     SCULPT_COVER: float = 150.0,
     SCULPT_HEADROOM: int = 5,
     SCULPT_UNDER: int = 4,
     SCULPT_PASSAGE: int = 7,
     SCULPT_CORE: int = 3,
     SCULPT_ROOM_CORES: int = 6,
     SCULPT_SLIVER: int = 8,
     SCULPT_CLAIM: int = 2,
     SCULPT_MARGIN: int = 3,
     SCULPT_PIT: int = 6,
     SCULPT_PIT_FILL: int = 3;

node Ground {
    has x: int,
        y: int,
        z: int,
        base: float = 0.0,
        cover: float = 0.0,
        area: int = 0,
        areas: list[int] = [],
        spots: int = 0,
        liquid: int = 0,
        surface: int = 0,
        sky: bool = False,
        roof: int = 0,
        plat: int = 0,
        top: bool = False,
        stage: int = 0,
        open: int = 9999,
        core: int = -1,
        space: int = -1,
        reach: int = -1,
        ceiling: int = 0,
        clear: int = 0;
}

edge Way: Ground --> Ground {
    has kind: int,
        model: int = 0;
}

node Sculpture {}

edge Spans: Sculpture --> Ground {}

obj LiftShaft {
    has model: int,
        box: AABB,
        travel: float,
        lowering: bool = False;
}

obj Sculpting {
    has atlas: LevelGraph | None = None,
        sculpture: Sculpture = Sculpture(),
        columns: dict[tuple[int, int], list[Ground]] = {},
        by_area: dict[int, list[Ground]] = {},
        lifts: list[LiftShaft] = [],
        spaces: list[Space] = [],
        by_space: dict[int, list[Ground]] = {},
        mass: Massing | None = None,
        offset: list[int] = [0, 0, 0],
        dressing: Dressing | None = None,
        liquids: list[list[Side]] = [],
        notes: list[str] = [];
    def moved(x: float, y: float, z: float) -> list[float];
    def ground_at(point: Vec3, area: int) -> Ground | None;
    def place_on(point: Vec3, area: int) -> list[float] | None;
    def ground_point(ground: Ground) -> list[float];
}

def bits_count(mask: int) -> int;
def sculpture_grounds(sculpture: Sculpture) -> list[Ground];
def lay_grounds(made: Sculpting);
def lift_levels(lift: LiftShaft) -> list[int];
def sculpt_steps(atlas: LevelGraph, dice: Stream, made: Sculpting) -> Iterator[str];

walker Inward {
    has edges: list[Ground] = [];

    can begin with Sculpture entry;

    can spread with Ground entry;
}

walker Cores {
    has number: int = 0;

    can join with Ground entry;
}

walker Claims {
    has seeds: list[Ground] = [],
        distance: dict[int, int] = {};

    can begin with Sculpture entry;

    can claim with Ground entry;
}

walker Passage {
    has number: int = 0;

    can join with Ground entry;
}

walker Paced {
    can pace with Ground entry;
}

def ground_key(ground: Ground) -> int;
def level_neighbours(ground: Ground) -> list[Ground];
def way_rank(kind: int) -> int;
def column_grounds(cx: int, cy: int, bodies: list[list[float]]) -> list[tuple[Ground, list[int]]];
def steep_ways(sculpture: Sculpture) -> list[list[Ground]];
def ground_columns(sculpture: Sculpture) -> dict[tuple[int, int], list[Ground]];
def strain(ground: Ground, z: int) -> int;
def column_allows(columns: dict[tuple[int, int], list[Ground]], ground: Ground, z: int) -> bool;
def ease_steep(sculpture: Sculpture, notes: list[str]);
def find_spaces(made: Sculpting, dice: Stream);
def box_cells(box: AABB, inset: float) -> list[tuple[int, int]];
def sculpt(made: Sculpting, dice: Stream);
def liquid_brushes(runs: list[list[int]], spaces: list[Space]) -> list[list[Side]];
def kit_index(kit: Kit) -> int;
def passage_lamps(made: Sculpting, dressing: Dressing);
