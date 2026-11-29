import os;

glob GRAPH_VERSION: int = 3;

node Place {
    has area: int,
        box: AABB = AABB(mins=Vec3(), maxs=Vec3()),
        center: Vec3 = Vec3(),
        floor: float = 0.0,
        liquid: int = 0,
        surface: float = 0.0,
        roof: float = 0.0,
        sky: bool = False,
        deadly: bool = False,
        mover: int = 0,
        resting: bool = False,
        flags: int = 0,
        contents: int = 0,
        way_out: bool = False,
        exits: list[str] = [],
        exit_needs: list[str] = [],
        start: bool = False,
        stage: int = -1;
}

edge Move: Place --> Place {
    has kind: int,
        to: int = 0,
        must: bool = True,
        model: int = 0,
        start: Vec3 = Vec3(),
        finish: Vec3 = Vec3(),
        time: int = 0,
        fall: bool = False,
        gate: int = 0,
        face_num: int = 0,
        edge_num: int = 0;
}

node Gate {
    has model: int,
        kind: str = "door",
        needs: list[str] = [],
        box: AABB = AABB(mins=Vec3(), maxs=Vec3()),
        travel: float = 0.0,
        motion: Vec3 = Vec3();
    def lowers -> bool;
}

edge Bars: Gate --> Place {}

node Opener {
    has kind: str,
        token: str,
        point: Vec3 = Vec3(),
        what: str = "",
        needs: list[str] = [];
}

edge DoneFrom: Opener --> Place {}

node Thing {
    has classname: str,
        game: str = "q1",
        point: Vec3 = Vec3(),
        spawnflags: int = 0,
        yaw: float = 0.0;
}

edge StandsIn: Thing --> Place {}

node LevelGraph {
    has name: str = "",
        game: str = "q1",
        start_yaw: float = 0.0,
        arena: bool = False,
        notes: list[str] = [];
}

edge Holds: LevelGraph --> Place {}

edge Guards: LevelGraph --> Gate {}

edge Offers: LevelGraph --> Opener {}

edge Contains: LevelGraph --> Thing {}

def graph_places(atlas: LevelGraph) -> list[Place];
def places_by_area(atlas: LevelGraph) -> dict[int, Place];

def graph_gates(atlas: LevelGraph) -> list[Gate];

def graph_openers(atlas: LevelGraph) -> list[Opener];

def graph_things(atlas: LevelGraph) -> list[Thing];
def graph_tokens(atlas: LevelGraph) -> list[str];
def thing_place(thing: Thing) -> Place | None;

def opener_places(opener: Opener) -> list[Place];

def barred_places(gate: Gate) -> list[Place];

def:priv graph_number(value: float) -> str;

def:priv graph_box(box: AABB) -> str;

def:priv graph_flag(value: bool) -> str;
def graph_text(atlas: LevelGraph) -> str;

def:priv graph_read_box(words: list[str], at: int) -> AABB;

def:priv graph_areas(word: str) -> list[int];
def graph_from_text(text: str) -> LevelGraph | None;
def write_graph(atlas: LevelGraph, path: str);
def read_graph(path: str) -> LevelGraph | None;
