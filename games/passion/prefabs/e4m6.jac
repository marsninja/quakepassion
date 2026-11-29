import math;

glob E4M6: str = "q1:e4m6";

glob E4M6_FOES: FoeMix = FoeMix(
    light=["monster_tarbaby", "monster_tarbaby", "monster_demon1"],
    strong=["monster_hell_knight"],
    heavy_light=["monster_hell_knight", "monster_demon1"],
    heavy_strong=["monster_shalrath"],
    heavy_scale=0.5,
);
def flood(build: Raising, x0: int, y0: int, z0: int, x1: int, y1: int, z1: int);
def pool_steps(build: Raising, x0: int, y: int, depth: int, width: int);
def onward_ports(prefab: Prefab) -> list[Port];
def port_door(build: Raising, prefab: Prefab, port: Port) -> Cue;
def fired_secret_door(
    build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, direction: int
) -> Cue;
def told(build: Raising, seconds: float, message: str) -> Cue;
def walk_into(
    dice: Stream, east: list[list[bool]], north: list[list[bool]], col0: int, col1: int, rows: int
);
def maze_links(dice: Stream, cols: int, rows: int, split: int) -> list[list[list[bool]]];
def braid(
    dice: Stream, links: list[list[list[bool]]], cols: int, rows: int, chance: float, split: int
);
def maze_ways(links: list[list[list[bool]]], cols: int, rows: int, i: int, j: int) -> int;
def cut_maze(
    build: Raising,
    links: list[list[list[bool]]],
    cols: int,
    rows: int,
    z0: int,
    z1: int,
    bare: list[list[int]] | None = None,
) -> list[list[int]];
def dead_end_mouth(
    links: list[list[list[bool]]], cols: int, rows: int, i: int, j: int
) -> list[list[int]];

node PainGate(Prefab) {
    has perch: int = 7,
        balcony: int = 6,
        cistern: int = 10,
        far: int = 8,
        crossing: int = 0,
        stair_side: int = 0,
        secret_here: bool = True,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node FloodedMaze(Prefab) {
    has cols: int = 6,
        rows: int = 4,
        way_in: int = 1,
        split: int = 0,
        wells: int = 3,
        cellar: bool = False,
        tall: int = 8,
        hub: bool = False;

    can choose with Lay entry;
    def port_cell(port: Port) -> list[int];

    can rise with Raise entry;
}

node ButtonCourt(Prefab) {
    has up: int = 8,
        top: int = 12,
        court: int = 22,
        far_ledge: int = 6,
        gallery: int = 4,
        both_galleries: bool = True,
        pool_here: bool = True,
        buttons: int = 0,
        lift_back: bool = True,
        lane: int = 8,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SpawnPit(Prefab) {
    has deep: int = 9,
        near: int = 7,
        pit: int = 12,
        far: int = 8,
        drawn_bridge: bool = False,
        flooded: bool = False,
        gallery_here: bool = True,
        teleport_out: bool = False,
        hi: int = 9,
        lane: int = 7,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SilverCistern(Prefab) {
    has key: str = "key_silver",
        ledge: int = 14,
        climb: int = 0,
        steps: int = 14,
        teleported: bool = False,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node UnholyAltar(Prefab) {
    has key: str = "",
        gh: int = 9,
        gallery: int = 4,
        both_galleries: bool = True,
        pool_here: bool = False,
        lift_up: bool = False,
        hall: int = 0,
        nave: int = 26,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E4M6_STRETCHES: list[list[str]] = [
    ["gate", "start"],
    ["maze", "flow"],
    ["labyrinth", "hub"],
    ["court", "flow"],
    ["court", "hub"],
    ["pit", "flow"],
    ["cistern", "keyroom"],
    ["altar", "end"],
    ["altar", "gate"],
];
def make_e4m6(name: str, key: str) -> Prefab;
