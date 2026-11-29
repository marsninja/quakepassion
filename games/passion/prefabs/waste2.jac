glob WASTE2: str = "q2:waste2";

glob WASTE2_FOES: FoeMix = FoeMix(
    light=["monster_soldier", "monster_gunner", "monster_gunner"],
    strong=["monster_berserk"],
    heavy_light=["monster_gladiator", "monster_gunner"],
    heavy_strong=["monster_gladiator"],
    scale=0.6,
    heavy_scale=0.4,
    flying="monster_flyer",
    flying_other="monster_floater",
    flying_odds=0.3,
);

node StationEntry(Prefab) {
    has tall: int = 16,
        first_y: int = 4,
        second_y: int = 8;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PumpStation(Prefab) {
    has control: int = 8,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node FilterBeds(Prefab) {
    has walk: int = 8,
        tall: int = 17,
        pad: bool = False,
        planks: list[int] = [];

    can choose with Lay entry;

    can rise with Raise entry;
}

node ValveGallery(Prefab) {
    has flight: int = 9,
        flights: int = 2,
        tall: int = 26,
        lift_up: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PumpControl(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 18,
        deck: int = 6,
        stairs: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node StationExit(Prefab) {
    has key: str = "",
        height: int = 14,
        stairs: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob WASTE2_STRETCHES: list[list[str]] = [
    ["entry", "start"],
    ["beds", "flow"],
    ["gallery", "flow"],
    ["station", "hub"],
    ["beds", "hub"],
    ["control", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_waste2(name: str, key: str) -> Prefab;
