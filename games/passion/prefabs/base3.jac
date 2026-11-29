glob BASE3: str = "q2:base3";
def base3_foe(dice: Stream, danger: float, heavy: bool = False) -> str;
def laser_fence(
    build: Raising, x: float, y: float, z: float, direction: int, box: list[float], off: Cue
);
def crates(build: Raising, spots: list[list[int]], z: int);

node DishYard(Prefab) {
    has pedestal: int = 4,
        walk: int = 7,
        walkway: bool = True,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DescentShaft(Prefab) {
    has deep: int = 20,
        gallery_here: bool = True,
        flooded: bool = False,
        tall: int = 10;

    can choose with Lay entry;

    can rise with Raise entry;
}

node FloodedLevel(Prefab) {
    has deep: int = 6,
        bridged: bool = False,
        both: bool = False,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ControlCenter(Prefab) {
    has sunk: int = 3,
        gallery: int = 7,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DishBooth(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        booth: int = 10,
        deep: int = 8,
        vault: bool = True,
        tall: int = 19;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CommExit(Prefab) {
    has key: str = "",
        deep: int = 7,
        by_lift: bool = False,
        tall: int = 10;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob BASE3_STRETCHES: list[list[str]] = [
    ["dish", "start"],
    ["shaft", "flow"],
    ["flooded", "flow"],
    ["control", "hub"],
    ["control", "flow"],
    ["booth", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_base3(name: str, key: str) -> Prefab;
