glob BASE1: str = "q2:base1";
def sparking(build: Raising, x: float, y: float, z: float, direction: int, every: float) -> Cue;
def charges(build: Raising, cue: Cue, points: list[list[float]], gap: float);
def base1_reward(dice: Stream) -> str;

node CanyonGate(Prefab) {
    has bunker: int = 4,
        tall: int = 22,
        arch: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CanyonBridge(Prefab) {
    has deep: int = 9,
        tall: int = 14,
        stream: int = 8,
        spur: bool = False,
        slime: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ControlYard(Prefab) {
    has tower: int = 7,
        tall: int = 22,
        hollow: bool = False,
        cargo: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BaseElevator(Prefab) {
    has drop: int = 12,
        landing: int = 7,
        tall: int = 22,
        down: bool = True,
        called: bool = False,
        stair_low: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CommCenter(Prefab) {
    has gallery: int = 9,
        tall: int = 18,
        twin: bool = True,
        dais: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SecurityRoom(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        deck_top: int = 6,
        tall: int = 14,
        stair_up: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LandingPad(Prefab) {
    has key: str = "",
        pad: int = 2,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob BASE1_STRETCHES: list[list[str]] = [
    ["canyon", "start"],
    ["bridge", "flow"],
    ["yard", "hub"],
    ["yard", "flow"],
    ["elevator", "flow"],
    ["comm", "flow"],
    ["comm", "hub"],
    ["security", "keyroom"],
    ["pad", "end"],
    ["pad", "gate"],
];
def make_base1(name: str, key: str) -> Prefab;
