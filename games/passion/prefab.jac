import math;
import os;

glob Q2_FOES: list[str] = [
         "monster_soldier_light",
         "monster_soldier",
         "monster_soldier_ss",
         "monster_infantry",
         "monster_gunner",
         "monster_berserk",
         "monster_gladiator",
         "monster_tank",
         "monster_tank_commander",
         "monster_parasite",
         "monster_flyer",
         "monster_hover",
         "monster_floater",
         "monster_brain",
         "monster_mutant",
         "monster_chick",
         "monster_medic",
         "monster_flipper",
         "monster_supertank",
         "monster_boss2",
         "monster_jorg",
         "monster_makron",
     ],
     PORT_WIDE: int = 4,
     PORT_HIGH: int = 8,
     PREFAB_MARGIN: int = 3,
     VAULT_ROOM: int = 34,
     PACE_BOSS: float = 1500.0;

obj Port {
    has face: int = 0,
        along: float = 0.0,
        floor: int = 0,
        wide: int = 4,
        high: int = 8,
        gate: str = "",
        number: int = 0,
        groups: list[int] = [],
        point: list[float] = [];
}

node Prefab {
    has title: str = "",
        source: str = "",
        number: int = 0,
        long: int = 8,
        wide: int = 8,
        low: int = 0,
        high: int = 8,
        enter: Port = Port(face=2),
        leaves: list[Port] = [],
        leave: Port | None = None,
        mirror: bool = False,
        turn: int = 0,
        ox: int = 0,
        oy: int = 0,
        oz: int = 0,
        gap: int = 0,
        rise: int = 0,
        via: Port | None = None,
        locked: str = "",
        taken: list[Port] = [],
        taken_index: list[int] = [],
        danger: float = 0.0,
        district: int = 0,
        cells: list[list[int]] = [],
        ways_in: list[Port] = [],
        ways: list[Port] = [],
        route: list[list[int]] = [],
        route_floor: int = 0,
        route_high: int = 8,
        route_door: list[float] = [],
        route_x: bool = True,
        loops: list[Loop] = [],
        pace: str = "steady";
}

edge Next: Prefab --> Prefab {}

obj Loop {
    has older: Prefab | None = None,
        mine: Port | None = None,
        theirs: Port | None = None;
}

def loop_path(later: Prefab, loop: Loop) -> list[list[float]];
def loop_boxes(later: Prefab, loop: Loop) -> list[list[int]];

node Cue {
    has items: list[dict[str, str]] = [],
        word: str = "cue";
}

edge Fires: Cue --> Cue {}

walker Wire {
    has build: Raising,
        name: str = "";

    can wire with Cue entry;
}

def prefab_point(prefab: Prefab, x: float, y: float) -> list[float];
def prefab_direction(prefab: Prefab, face: int) -> int;
def prefab_step(direction: int) -> list[int];
def port_middle(prefab: Prefab, port: Port) -> list[float];
def prefab_box(prefab: Prefab) -> list[int];
def boxes_meet(a: list[int], b: list[int], margin: int) -> bool;
def prefab_ancestors(prefab: Prefab) -> list[Prefab];
def stacked_cells(a: list[int], b: list[int]) -> int;
def beside_span(a: list[int], b: list[int]) -> int;
def passage_box(
    start: list[float],
    direction: int,
    gap: int,
    wide: int = PORT_WIDE,
    floor: int = -100000,
    high: int = 8,
    rise: int = 0,
) -> list[int];

walker Lay {
    has dice: Stream,
        laid: list[Prefab] = [],
        taken: list[list[int]] = [],
        filled: set[int] = set(),
        fits: bool = True,
        notes: list[str] = [];
    def cell_key(x: int, y: int, z: int) -> int;
    def world_cells(prefab: Prefab) -> list[list[int]];
    def passage_cells(
        start: list[float], direction: int, gap: int, wide: int, high: int, floor: int
    ) -> list[list[int]];
    def clear_of(cells: list[list[int]]) -> bool;
    def fill(cells: list[list[int]]);

    can go with Prefab entry;
    def parent_of(prefab: Prefab) -> Prefab;
    def take(last: Prefab, index: int, prefab: Prefab);
    def dice_for(prefab: Prefab) -> Stream;
    def route_of(
        start: list[float], direction: int, first: int, bend: int, second: int, wide: int
    ) -> list[list[float]];
    def place_by_cells(prefab: Prefab, dice: Stream) -> bool;
    def place(prefab: Prefab);
    def close_loops(chain: list[Prefab], most: int);
}

obj RockWant {
    has low: Vec3,
        high: Vec3;
}

obj Raising {
    has mass: Massing,
        dice: Stream,
        district: int = 0,
        spaces: list[Space] = [],
        casting: Casting = Casting(),
        rocks: list[RockWant] = [],
        fills: list[RockWant] = [],
        wet: dict[int, int] = {},
        raising: Prefab | None = None,
        notes: list[str] = [],
        cues: list[Cue] = [],
        cue_count: int = 0,
        loose_foes: dict[int, list[dict[str, str]]] = {};
    def begin(prefab: Prefab) -> Stream;

    def:priv lying -> Prefab;
    def cells(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float) -> list[float];
    def units(x: float, y: float, z: float) -> Vec3;
    def box_units(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float) -> list[Vec3];
    def heading(angle: float) -> int;
    def facing(direction: int) -> int;

    def:priv carve_cells(found: list[float], owner: int);
    def room(
        x0: int,
        y0: int,
        z0: int,
        x1: int,
        y1: int,
        z1: int,
        role: str = "room",
        variant: int = 0,
        sky: bool = False,
        flood: int = 0,
        deadly: bool = False,
    ) -> Space;
    def space(x0: int, y0: int, z0: int, x1: int, y1: int, z1: int, district: int) -> Space;
    def liquid(x: int, y: int, z: int, code: int);
    def widen(space: Space, x0: int, y0: int, z0: int, x1: int, y1: int, z1: int);
    def solid(x0: int, y0: int, z0: int, x1: int, y1: int, z1: int);
    def hollow(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float);
    def level(space: Space, z: int);
    def keep(space: Space, x: int, y: int, z: int);
    def doorway(space: Space, port: Port);
    def name(word: str) -> str;
    def put_at(fields: dict[str, str], x: float, y: float, z: int);
    def put_box(
        fields: dict[str, str],
        x0: float,
        y0: float,
        z0: float,
        x1: float,
        y1: float,
        z1: float,
        material: str,
    );
    def start(x: float, y: float, z: int, angle: float);
    def foe(
        x: float,
        y: float,
        z: int,
        kind: str,
        angle: float,
        target: str = "",
        waits: Cue | None = None,
        patrol: list[list[float]] | None = None,
    );
    def thin(prefab: Prefab, share: float, dice: Stream);
    def path(points: list[list[float]], z: int, loop: bool, pause: float = 0.0) -> str;
    def cue(items: list[dict[str, str]], word: str) -> Cue;
    def cue_name(word: str) -> str;
    def wire_cues;
    def touch(
        x0: float,
        y0: float,
        z0: float,
        x1: float,
        y1: float,
        z1: float,
        once: bool = True,
        message: str = "",
    ) -> Cue;
    def secret(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float) -> Cue;
    def waiting -> Cue;
    def push(x: float, y: float, z: float, direction: int, shot: bool = False) -> Cue;
    def opened(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float) -> Cue;
    def sinking(x0: float, y0: float, x1: float, y1: float, top: int, drop: int) -> Cue;
    def drawn(x0: float, y0: float, x1: float, y1: float, top: int, sink: int) -> Cue;
    def delay(seconds: float) -> Cue;
    def tally(count: int, message: str) -> Cue;
    def put_point(fields: dict[str, str], x: float, y: float, z: float, game: str);
    def breakable(
        x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, health: int
    ) -> Cue;
    def spikes(x: float, y: float, z: float, direction: int) -> Cue;
    def explosion(x: float, y: float, z: float, damage: int = 0) -> Cue;
    def sparks(x: float, y: float, z: float, direction: int) -> Cue;
    def timer(seconds: float) -> Cue;
    def objective(message: str, primary: bool = True) -> Cue;
    def summon(
        x0: int, y0: int, z0: int, kind: str, tx: float, ty: float, tz: int, angle: float
    ) -> Cue;
    def rising_steps(x: int, y: int, z: int, direction: int, count: int, width: int) -> Cue;
    def train(
        size: list[float], stops: list[list[float]], speed: float, pause: float, fired: bool = False
    ) -> Cue;
    def supply(x: float, y: float, z: int, kind: str, game: str = "q1");
    def rising_door(
        x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, fields: dict[str, str]
    );
    def button(
        x: float, y: float, z: float, direction: int, target: str, shot: bool = False
    ) -> dict[str, str];
    def bridge(
        x0: float, y0: float, x1: float, y1: float, top: int, sink: int, target: str
    ) -> dict[str, str];
    def relay(x: float, y: float, z: int, name: str, target: str);
    def counter(x: float, y: float, z: int, name: str, count: int, target: str, message: str);
    def pool(
        x0: int,
        y0: int,
        z0: int,
        x1: int,
        y1: int,
        z1: int,
        code: int,
        brim: bool = False,
        steps: bool = True,
        both: bool = False,
    ) -> Space;
    def teleporter(x: float, y: float, z: int, tx: float, ty: float, tz: int, angle: float);
    def jump_pad(x: float, y: float, z: int, tx: float, ty: float, tz: int);
    def secret_door(
        x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, direction: int
    );
    def way_out(x: float, y: float, z: int);
    def join(before: Prefab, after: Prefab);
    def loop_passage(later: Prefab, loop: Loop);
    def join_route(gate: str, after: Prefab);
    def passage_door(
        gate: str, along_x: bool, mid: float, lo: float, hi: float, floor: int, high: int
    );
    def weave(chain: list[Prefab], hatching: bool = True);
    def vault(chain: list[Prefab], dice: Stream);

    def:priv vault_stretch(prefab: Prefab, boxes: list[list[float]], dice: Stream);
    def:priv rock_over(x: int, y: int, z: int, most: int) -> int;

    def:priv vault_patch(
        patch: list[int], z: int, boxes: list[list[float]], dice: Stream, tall: int
    );
    def entity_boxes -> list[list[float]];
    def clear_of_entities(box: list[float], taken: list[list[float]]) -> bool;
    def level_floor(x: int, y: int, z: int) -> bool;
    def hatch(upper: Prefab, lower: Prefab, taken: list[list[float]]) -> bool;
    def window(one: Prefab, other: Prefab, taken: list[list[float]]) -> bool;
    def shortcut(later: Prefab, older: Prefab, taken: list[list[float]]) -> bool;
    def settle_liquids;
    def rock_round(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float);
    def settle_rocks;
}

walker Pace {
    has build: Raising,
        dice: Stream,
        depth: int = 1,
        last: str = "rest";

    can go with Prefab entry;
}

walker Raise {
    has build: Raising;

    can go with Prefab entry;
}
