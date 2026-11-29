glob MINE2: str = "q2:mine2";

glob MINE2_FOES: FoeMix = FoeMix(
    light=["monster_soldier_ss", "monster_soldier_ss", "monster_gunner"],
    strong=["monster_berserk"],
    heavy_light=["monster_berserk", "monster_gunner"],
    heavy_strong=["monster_gladiator"],
    scale=0.8,
    heavy_scale=0.6,
);

node ElevatorStation(Prefab) {
    has storey: int = 9,
        low_stair: bool = True,
        high_stair: bool = True,
        tall: int = 10;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BoreholeStair(Prefab) {
    has flight: int = 7,
        flights: int = 3,
        well: int = 9,
        exit_at: int = 1;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ConveyorWorks(Prefab) {
    has channel: int = 12,
        buckets: int = 2,
        fired: bool = True,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node MachineHall(Prefab) {
    has booth_x: int = 12,
        low_door: int = 6,
        low_switch: int = 10,
        by_lift: bool = False,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node FloodedSump(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        deep: int = 6,
        tall: int = 12;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ShaftBottom(Prefab) {
    has key: str = "",
        shaft: int = 14,
        tall: int = 12;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob MINE2_STRETCHES: list[list[str]] = [
    ["station", "start"],
    ["borehole", "flow"],
    ["conveyor", "flow"],
    ["machines", "hub"],
    ["sump", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_mine2(name: str, key: str) -> Prefab;
