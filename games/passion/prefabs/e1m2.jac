glob E1M2: str = "q1:e1m2";
def e1m2_foe(dice: Stream, danger: float, heavy: bool = False, flying: bool = False) -> str;
def port_gate(build: Raising, long: int, wide: int, port: Port) -> Cue;
def port_touch(build: Raising, long: int, wide: int, port: Port, deep: int) -> Cue;

node MoatGate(Prefab) {
    has terr: int = 5,
        top: int = 5,
        court: int = 4,
        moat: int = 6,
        bank: int = 3,
        wall_h: int = 9,
        bailey: int = 12,
        lane: int = 8,
        tall: int = 20,
        crossing: int = 0,
        climb: int = 0,
        rampart: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SpikeCorridor(Prefab) {
    has below_w: int = 10,
        g: int = 6,
        tall: int = 15,
        climb: int = 0,
        trap: int = 0,
        water: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BarredHall(Prefab) {
    has hall: int = 20,
        chamber: int = 7,
        g: int = 7,
        tall: int = 19,
        twin: bool = False,
        middle: bool = False,
        press: int = 0,
        wet: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Drawbridge(Prefab) {
    has near: int = 8,
        span: int = 8,
        far_side: int = 5,
        walk: int = 8,
        headroom: int = 18,
        lane: int = 4,
        press: int = 0;

    can choose with Lay entry;

    can rise with Raise entry;
}

node FloodedPassage(Prefab) {
    has room_a: int = 9,
        tunnel: int = 6,
        room_b: int = 10,
        lane: int = 5,
        tall: int = 18,
        open_water: bool = False,
        lifted: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node FerryHall(Prefab) {
    has near: int = 6,
        span: int = 12,
        far_side: int = 6,
        hw: int = 18,
        ledge: int = 6,
        tall: int = 22,
        wet: bool = True,
        twin: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GreatHall(Prefab) {
    has gallery: int = 10,
        tall: int = 24,
        ring: bool = True,
        climb: int = 0;

    can choose with Lay entry;

    can rise with Raise entry;
}

node KeyTower(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 14,
        tall: int = 18,
        dais: int = 6,
        rise_to: int = 8,
        climb: int = 0;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CastleExit(Prefab) {
    has key: str = "",
        wall_x: int = 16,
        tall: int = 16,
        balcony: int = 6,
        sunk: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E1M2_STRETCHES: list[list[str]] = [
    ["moat", "start"],
    ["spikes", "flow"],
    ["barred", "flow"],
    ["drawbridge", "flow"],
    ["flooded", "flow"],
    ["ferry", "flow"],
    ["great", "hub"],
    ["key", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_e1m2(name: str, key: str) -> Prefab;
