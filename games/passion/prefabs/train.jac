glob TRAIN: str = "q2:train";
def blaster(build: Raising, x: float, y: float, z: float, direction: int, cue: Cue);

node StationPlatform(Prefab) {
    has bed: int = 6,
        gantry: bool = True,
        flooded: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TrackTunnel(Prefab) {
    has bed: int = 6,
        flooded: bool = False,
        tall: int = 13;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TrainChasm(Prefab) {
    has deep: int = 12,
        gap: int = 14,
        lane: int = 6,
        started: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GreatLift(Prefab) {
    has height: int = 30,
        twin: bool = False,
        tall: int = 40;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Concourse(Prefab) {
    has rise_by: int = 6,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BlasterHall(Prefab) {
    has room_up: int = 8,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SignalBox(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        box: int = 7,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node StationExit(Prefab) {
    has key: str = "",
        bed: int = 6,
        tall: int = 13;

    can choose with Lay entry;

    can rise with Raise entry;
}

def warren_floor(col: int, row: int) -> int;

node ServiceWarren(Prefab) {
    has cols: int = 3,
        room_x: int = 7,
        room_y: int = 7,
        tall: int = 14;

    def box_of(col: int, row: int) -> list[int];

    can choose with Lay entry;

    can rise with Raise entry;
}

glob TRAIN_STRETCHES: list[list[str]] = [
    ["platform", "start"],
    ["tunnel", "flow"],
    ["chasm", "flow"],
    ["lift", "flow"],
    ["lift", "hub"],
    ["concourse", "hub"],
    ["concourse", "flow"],
    ["blasters", "flow"],
    ["warren", "flow"],
    ["signal", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_train(name: str, key: str) -> Prefab;
