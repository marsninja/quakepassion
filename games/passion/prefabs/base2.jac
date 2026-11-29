glob BASE2: str = "q2:base2";
def spark_timer(build: Raising, x: float, y: float, z: float, direction: int, seconds: float);
def blast_chain(build: Raising, cue: Cue, points: list[list[float]]);
def spawn_in(
    build: Raising,
    dice: Stream,
    danger: float,
    cue: Cue,
    spots: list[list[float]],
    z: int,
    angle: float,
    heavy: bool = False,
);
def guard_closet(
    build: Raising,
    dice: Stream,
    danger: float,
    x: int,
    y: int,
    face: int,
    cue: Cue,
    z: int,
    heavy: bool = False,
);
def panel_stash(build: Raising, x: int, z: int);

node SewerEntry(Prefab) {
    has deep: int = 6,
        upper: int = 7,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node InstallationLobby(Prefab) {
    has gallery: int = 6,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BlastCorridor(Prefab) {
    has walk: int = 6,
        tall: int = 13;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PumpRoom(Prefab) {
    has deep: int = 12,
        by_stair: bool = False,
        tall: int = 10;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ReactorRing(Prefab) {
    has deep: int = 6,
        drawn_bridge: bool = False,
        lift_out: bool = False,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ServerRacks(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        walk: int = 8,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node InstallationExit(Prefab) {
    has key: str = "",
        gantry: bool = True,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob BASE2_STRETCHES: list[list[str]] = [
    ["sewer", "start"],
    ["lobby", "flow"],
    ["corridor", "flow"],
    ["pump", "flow"],
    ["pump", "hub"],
    ["reactor", "hub"],
    ["reactor", "flow"],
    ["racks", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_base2(name: str, key: str) -> Prefab;
