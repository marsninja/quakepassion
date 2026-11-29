import math;

obj VisReport {
    has cells: int = 0,
        hidden: int = 0,
        pairs: int = 0,
        rays: int = 0,
        capped: bool = False,
        leaves: int = 0,
        portals: int = 0,
        areas: int = 0,
        buried: int = 0,
        leaked: bool = False;
}

glob BAKE_BY_PLANES: float = 1.0;
def scene_occluder(scene: Scene) -> BrushOccluder;
def:priv cut_plan(bsp: Bsp, low: Vec3, high: Vec3, cell: float) -> int;
def leaf_at(bsp: Bsp, head: int, point: Vec3) -> int;
def:priv in_solid(occluder: BrushOccluder, point: Vec3) -> bool;
def:priv cells_touch(first: Leaf, second: Leaf) -> bool;

obj CellJob {
    has made: LiveLevel,
        outcome: VisReport = VisReport(),
        budget: int = 1500000,
        occluder: BrushOccluder = BrushOccluder(),
        count: int = 0,
        marks: list[list[Vec3]] = [],
        lattice: list[list[Vec3]] = [],
        beside: list[list[int]] = [],
        reached: list[list[bool]] = [],
        waiting: list[tuple[int, int]] = [],
        turn: int = 0,
        seeded: bool = False,
        eyes: list[list[Vec3]] = [],
        sees: list[list[bool]] = [],
        phase: str = "done",
        row: int = 0,
        said: float = 0.0;

    def finished -> bool;
    def share -> float;
    def step(limit: int) -> bool;
}

def cell_job(scene: Scene, made: LiveLevel, cell: float = 256.0, budget: int = 1500000) -> CellJob;
def bake_cells(
    scene: Scene, made: LiveLevel, cell: float = 256.0, budget: int = 1500000
) -> VisReport;
def cell_sees(bsp: Bsp, first: int, second: int) -> bool;

glob CUT_SLACK: float = 0.1;

obj Piece {
    has sides: list[Side],
        shape: list[list[Vec3]] = [],
        kind: int = 0,
        portal: int = 0;
}

obj Region {
    has sides: list[Side],
        shape: list[list[Vec3]] = [],
        pieces: list[Piece] = [],
        above: int = -1,
        front: bool = False;
}

node BakeLeaf {
    has index: int,
        solid: bool = False,
        portal: int = 0,
        outer: bool = False,
        reached: bool = False,
        filled: bool = False,
        cluster: int = -1,
        area: int = 0;
}

edge Opening: BakeLeaf --> BakeLeaf {
    has portal: int = 0,
        to: int = 0,
        side: int = 0;
}

walker ReachLeaves {
    can spread with BakeLeaf entry;
}

walker AreaFlood {
    has area: int;

    can spread with BakeLeaf entry;
}

walker SightFlood {
    has occluder: BrushOccluder,
        eyes: list[Vec3],
        marks: list[list[Vec3]],
        leaves: list[BakeLeaf],
        seen: list[bool],
        source: int,
        rays: int = 0,
        limit: int = 0;

    can look with BakeLeaf entry;
}

def:priv plane_kind(sides: list[Side]) -> int;
def:priv trimmed(sides: list[Side]) -> tuple[list[Side], list[list[Vec3]]];
def:priv reaches(shape: list[list[Vec3]], plane: Plane3) -> tuple[bool, bool];
def:priv portal_points(points: list[Vec3], shares: list[float]) -> list[Vec3];

obj PlaneJob(CellJob) {
    has scene: Scene | None = None,
        low: Vec3 = Vec3(),
        high: Vec3 = Vec3(),
        head: int = -1,
        regions: list[Region] = [],
        faces: list[int] = [],
        shapes: list[list[list[Vec3]]] = [],
        bounds: list[list[Side]] = [],
        cells: list[BakeLeaf] = [],
        portals: list[list[Vec3]] = [],
        normals: list[Vec3] = [],
        ends: list[int] = [],
        clusters: list[int] = [],
        rows: bytearray = bytearray(),
        cut: int = 0;
    def share -> float;
    def step(limit: int) -> bool;
    def attach(region: Region, number: int);
    def choose(region: Region) -> Plane3 | None;
    def split_next -> int;
    def make_leaf(region: Region);
    def face_leaves(points: list[Vec3], facing: Vec3) -> list[int];
    def join;
    def look_from(cluster: int);

    def write;
}

def plane_job(scene: Scene, made: LiveLevel, budget: int = 3000000) -> PlaneJob;
def bake_planes(scene: Scene, made: LiveLevel, budget: int = 3000000) -> VisReport;
def:priv portal_number(value: float) -> str;
def portal_file_text(made: LiveLevel) -> str;
def portal_file_windings(text: str) -> list[list[Vec3]] | None;
