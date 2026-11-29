glob JAIL5: str = "q2:jail5";

glob JAIL5_FOES: FoeMix = FoeMix(
    light=["monster_soldier", "monster_soldier_ss", "monster_soldier_light"],
    strong=["monster_mutant", "monster_infantry"],
    heavy_light=["monster_soldier_ss", "monster_mutant"],
    heavy_strong=["monster_tank"],
    heavy_scale=0.5,
    flying="monster_flyer",
);
def crate_heaps(
    build: Raising,
    dice: Stream,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    z: int,
    count: int,
    clear: list[list[int]],
);

node GuardCourtyard(Prefab) {
    has porch: int = 3,
        walk: int = 10,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Battlement(Prefab) {
    has wall: int = 9,
        tall: int = 21;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Barracks(Prefab) {
    has gallery: int = 7,
        by_lift: bool = False,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PowerTrench(Prefab) {
    has deep: int = 5,
        booth: int = 11,
        width: int = 10,
        drawn_bridge: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Armory(Prefab) {
    has gallery: int = 8,
        by_lift: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CaptainQuarters(Prefab) {
    has key: str = "key_silver",
        steps: int = 9,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GuardExit(Prefab) {
    has key: str = "",
        dais: int = 3,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob JAIL5_STRETCHES: list[list[str]] = [
    ["courtyard", "start"],
    ["battlement", "flow"],
    ["barracks", "hub"],
    ["barracks", "flow"],
    ["trench", "flow"],
    ["armory", "flow"],
    ["armory", "hub"],
    ["captain", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_jail5(name: str, key: str) -> Prefab;
