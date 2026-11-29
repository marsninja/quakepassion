import math;

glob BP_SOLID: int = 0,
     BP_AIR: int = 1,
     BP_WATER: int = 2,
     BP_SLIME: int = 3,
     BP_LAVA: int = 4,
     BP_SKY: int = 5;

obj Thing {
    has classname: str,
        fields: dict[str, str] = {},
        point: Vec3 = Vec3(),
        low: Vec3 = Vec3(),
        high: Vec3 = Vec3(),
        brush: bool = False,
        region: int = -1;
}

node Region {
    has number: int,
        cells: int = 0,
        x0: int = 1 << 30,
        y0: int = 1 << 30,
        z0: int = 1 << 30,
        x1: int = -(1 << 30),
        y1: int = -(1 << 30),
        z1: int = -(1 << 30),
        start: bool = False,
        way_out: bool = False,
        things: list[int] = [];
}

edge Cut: Region --> Region {
    has doors: list[int] = [];
}

node Blueprint {
    has spec: str,
        game: str = "q1",
        ox: int = 0,
        oy: int = 0,
        oz: int = 0,
        nx: int = 0,
        ny: int = 0,
        nz: int = 0,
        codes: list[int] = [],
        regions: list[int] = [],
        things: list[Thing] = [],
        atlas: LevelGraph | None = None,
        cuts: set[int] = set(),
        notes: list[str] = [];

    def index(x: int, y: int, z: int) -> int;

    def inside(x: int, y: int, z: int) -> bool;

    def code(x: int, y: int, z: int) -> int;
    def open(x: int, y: int, z: int) -> bool;
    def cell_of(point: Vec3) -> list[int];
    def region_at(point: Vec3) -> int;
}

edge Splits: Blueprint --> Region {}

def bp_code_of(contents: int) -> int;
def bp_leaf_contents(bsp: Bsp, head: int, x: float, y: float, z: float) -> int;
def bp_vector(text: str) -> Vec3;
def read_blueprint(spec: str) -> Blueprint;
def bp_cut_door(thing: Thing, cut: set[int]) -> bool;
def bp_doorways(atlas: LevelGraph) -> set[int];
def bp_thing_cells(made: Blueprint, thing: Thing) -> list[list[int]];

glob BP_REGION_LEAST: int = 40;
def bp_root(owner: dict[int, int], area: int) -> int;
def split_regions(made: Blueprint, atlas: LevelGraph);
def blueprint_regions(made: Blueprint) -> list[Region];
