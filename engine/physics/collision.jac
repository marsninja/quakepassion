node HullCell {
    has normal: Vec3 = Vec3(),
        distance: float = 0.0,
        contents: int = 0,
        planes: list[Vec3] = [],
        distances: list[float] = [],
        point_distances: list[float] = [],
        facet: bool = False,
        flipped: list[bool] = [],
        point_blocking: bool = True,
        climbable: bool = False,
        conveyor: Vec3 | None = None;
}

edge HullFront: HullCell --> HullCell {}

edge HullBack: HullCell --> HullCell {}

obj Trace {
    has fraction: float = 1.0,
        normal: Vec3 = Vec3(),
        start_solid: bool = False,
        surface_clip: bool = False,
        hull: int = -1,
        model: int = -1,
        end: Vec3 = Vec3(),
        climbable: bool = False,
        conveyor: Vec3 | None = None,
        all_solid: bool = False;
}

obj BodyBox {
    has lo: Vec3 = Vec3(),
        hi: Vec3 = Vec3(),
        planes: bool = True;
    def reach_low -> Vec3;
    def reach_high -> Vec3;
}

def hull_plane_distance(
    cell: HullCell, i: int, point: bool, top_drop: float, body: BodyBox | None
) -> float;
def facet_crossing(d1: float, d2: float) -> float;
def facet_sweep(
    cell: HullCell, start: Vec3, finish: Vec3, point: bool, top_drop: float, body: BodyBox | None
) -> Trace;
def box_plane_distance(normal: Vec3, distance: float, mins: Vec3, maxs: Vec3) -> float;
def leaf_sweep(
    cell: HullCell,
    start: Vec3,
    finish: Vec3,
    point: bool,
    top_drop: float,
    body: BodyBox | None = None,
) -> Trace;

obj SweepSpan {
    has cell: HullCell,
        low: float,
        high: float,
        normal: Vec3,
        depth: int;
}

walker Sweep {
    has start: Vec3,
        finish: Vec3,
        top_drop: float = 0.0,
        point: bool = False,
        escape: bool = False,
        low: float = 0.0,
        high: float = 1.0,
        entry_normal: Vec3 = Vec3(),
        depth: int = 0,
        body: BodyBox | None = None,
        result: Trace = Trace(),
        pending: list[SweepSpan] = [],
        opened: bool = False;

    def hit(fraction: float, normal: Vec3, start_solid: bool);
    def follow(targets: list[HullCell], low: float, high: float, normal: Vec3);

    can intersect with HullCell entry;
}

node HullGroup {
    has bounds: AABB,
        indices: list[int] = [];
}

edge HullChild: HullGroup --> HullGroup {}

def segment_meets_box(
    start: Vec3, finish: Vec3, box: AABB, low: Vec3 = Vec3(), high: Vec3 = Vec3()
) -> bool;
def slab(
    origin: float, delta: float, low: float, high: float, enter: float, leave: float
) -> tuple[float, float];

walker FindHulls {
    has mins: Vec3,
        maxs: Vec3,
        start: Vec3 = Vec3(),
        finish: Vec3 = Vec3(),
        low: Vec3 = Vec3(),
        high: Vec3 = Vec3(),
        indices: list[int] = [];

    can select with HullGroup entry;
}

def group_hulls(bounds: list[AABB], indices: list[int], depth: int = 0) -> HullGroup;

obj CollisionRevision {
    has serial: int = 0,
        changes: dict[int, int] = {};

    def touch(index: int);
}

def hull_sweep(
    hull: HullCell,
    start: Vec3,
    finish: Vec3,
    offset: Vec3,
    top_drop: float = 0.0,
    point: bool = False,
    turn: Basis | None = None,
    body: BodyBox | None = None,
    escape: bool = False,
) -> Trace;

obj CollisionMap {
    has revision: CollisionRevision = CollisionRevision(),
        hulls: list[HullCell] = [],
        point_hulls: list[HullCell] = [],
        offsets: list[Vec3] = [],
        turns: dict[int, Basis] = {},
        models: list[int] = [],
        disabled: set[int] = set(),
        bounds: list[AABB] = [],
        groups: list[HullGroup] = [],
        eye_height: float = 22.0,
        top_drop: float = 0.0,
        hull_mins: Vec3 = Vec3(x=-16.0, y=-16.0, z=-24.0),
        hull_maxs: Vec3 = Vec3(x=16.0, y=16.0, z=32.0),
        large_hulls: list[HullCell] = [],
        body: BodyBox | None = None,
        brush_box: AABB | None = None,
        clips: set[int] = set(),
        player_clips: set[int] = set(),
        monster_clips: set[int] = set(),
        mask: str = "player",
        no_impact: dict[int, list[Vec3]] = {},
        no_marks: dict[int, list[Vec3]] = {};
    def for_body(
        height: float,
        drop: float = 0.0,
        mins: Vec3 | None = None,
        maxs: Vec3 | None = None,
        mask: str = "player",
    ) -> CollisionMap;
    def passed -> set[int];
    def passes(index: int) -> bool;
    def fit_body(mins: Vec3, maxs: Vec3);
    def hull_box -> AABB;
    def body_key -> str;
    def surface_class(trace: Trace) -> int;

    def set_offset(index: int, offset: Vec3);
    def set_turn(index: int, turn: Basis | None);
    def allow_rotation(index: int);
    def reaches(index: int, point: Vec3, margin: float) -> bool;

    def set_disabled(index: int, disabled: bool);

    def add_box(lo: Vec3, hi: Vec3, offset: Vec3, mins: Vec3, maxs: Vec3);

    def add_brush(
        normals: list[Vec3], distances: list[float], mins: Vec3, maxs: Vec3, offset: Vec3
    );
    def add_patch(collide: PatchCollide, mins: Vec3, maxs: Vec3, offset: Vec3);

    def reindex;
    def trace(
        start: Vec3,
        finish: Vec3,
        exclude: list[int] = [],
        top_drop: float = -1.0,
        point: bool = False,
        escape: bool = False,
    ) -> Trace;

    def trace_point(start: Vec3, finish: Vec3, exclude: list[int] = []) -> Trace;
}
