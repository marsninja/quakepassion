import math;

glob DERIVED_DROPPED: list[str] = [
    "info_player_start",
    "info_player_coop",
    "info_player_deathmatch",
    "info_intermission",
    "trigger_changelevel",
    "func_episodegate",
    "func_bossgate",
    "trigger_setskill",
    "worldspawn",
];

obj Doorway {
    has doors: list[int] = [],
        face: int = 0,
        a0: int = 0,
        a1: int = 0,
        floor: int = 0,
        top: int = 0,
        path: list[list[int]] = [],
        out_x: float = 0.0,
        out_y: float = 0.0,
        clear: bool = True,
        gate: str = "",
        owned: bool = False,
        reach: list[int] = [],
        reaches_exit: bool = False;
}

obj Piece {
    has plan: Blueprint,
        region: int,
        x0: int = 0,
        y0: int = 0,
        z0: int = 0,
        x1: int = 0,
        y1: int = 0,
        z1: int = 0,
        doorways: list[Doorway] = [],
        start: bool = False,
        way_out: bool = False,
        keys: list[str] = [],
        district: int = 0,
        title: str = "",
        cells: list[list[int]] = [],
        start_reach: list[int] = [],
        freed: set[int] = set();
    def can_begin -> bool;

    def can_end -> bool;

    def can_join -> bool;
}

def derived_district(spec: str) -> int;
def derived_openers(plan: Blueprint, name: str) -> list[int];
def derived_key(fields: dict[str, str]) -> str;
def derived_doorway(plan: Blueprint, region: int, doors: list[int], piece: Piece) -> Doorway;
def derived_stuck(atlas: LevelGraph) -> set[int];
def derived_groups(plan: Blueprint, piece: Piece);
def derived_flood(onward: dict[int, list[int]], starts: list[int]) -> dict[int, bool];
def derived_pieces(plan: Blueprint) -> list[Piece];
def derived_library(specs: list[str], notes: list[str]) -> list[Piece];
def derived_live_names(plan: Blueprint, things: list[int]) -> dict[str, int];

node Derived(Prefab) {
    has piece: Piece | None = None,
        role: str = "middle";

    can choose with Lay entry;

    can rise with Raise entry;
    def put_thing(
        build: Raising, thing: Thing, names: set[str], live: dict[str, int], space: Space
    );
}
