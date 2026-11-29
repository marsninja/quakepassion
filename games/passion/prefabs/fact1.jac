glob FACT1: str = "q2:fact1";

glob FACT1_FOES: FoeMix = FoeMix(
    light=["monster_soldier_ss", "monster_gunner", "monster_soldier"],
    strong=["monster_hover", "monster_parasite"],
    heavy_light=["monster_gunner", "monster_berserk"],
    heavy_strong=["monster_gladiator"],
    scale=0.7,
    heavy_scale=0.5,
);
def crate(build: Raising, x: int, y: int, z: int) -> Cue;

node ReceivingDock(Prefab) {
    has channel: int = 11,
        bridges: int = 2,
        deck: int = 9,
        rising: bool = False,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SorterBelts(Prefab) {
    has first: int = 4,
        by_lift: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ProcessingFloor(Prefab) {
    has walk: int = 7,
        by_lift: bool = True,
        across: bool = True,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SlimeCanal(Prefab) {
    has bank: int = 6,
        deck: int = 8,
        pier_end: int = 20,
        tall: int = 24;

    can choose with Lay entry;

    can rise with Raise entry;
}

node RemoteDoor(Prefab) {
    has deck: int = 7,
        way_up: int = 0,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node FreightLift(Prefab) {
    has up: int = 15,
        down: bool = False,
        lift_x: int = 5,
        tall: int = 24;

    can choose with Lay entry;

    can rise with Raise entry;
}

def freight_guard(dice: Stream, danger: float) -> str;

node ShippingOffice(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        office: int = 6,
        by_lift: bool = True,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LoadingBay(Prefab) {
    has key: str = "",
        dock: int = 3,
        shot: bool = False,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob FACT1_STRETCHES: list[list[str]] = [
    ["dock", "start"],
    ["belts", "flow"],
    ["remote", "flow"],
    ["freight", "flow"],
    ["canal", "flow"],
    ["processing", "hub"],
    ["office", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_fact1(name: str, key: str) -> Prefab;
