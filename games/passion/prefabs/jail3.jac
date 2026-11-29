glob JAIL3: str = "q2:jail3";

glob JAIL3_FOES: FoeMix = FoeMix(
    light=["monster_infantry", "monster_gunner", "monster_soldier_ss"],
    strong=["monster_gladiator"],
    heavy_light=["monster_gunner", "monster_gladiator"],
    heavy_strong=["monster_tank"],
    heavy_scale=0.5,
    flying="monster_flyer",
);

node Checkpoint(Prefab) {
    has booth: int = 4,
        walk: int = 8,
        lasers: bool = True,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CliffRamps(Prefab) {
    has flight: int = 6,
        by_lift: bool = False,
        cave: bool = True,
        tall: int = 26;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ComplexCore(Prefab) {
    has upper: int = 8,
        east_lift: bool = False,
        vent: bool = True,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SecurityPyramid(Prefab) {
    has tier: int = 2,
        tiers: int = 4,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TramShaft(Prefab) {
    has climb: int = 13,
        box: int = 12,
        tall: int = 20,
        landing: list[float] = [];

    can choose with Lay entry;

    can rise with Raise entry;
}

node ButtonCage(Prefab) {
    has key: str = "key_silver",
        shot: bool = False,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ComplexExit(Prefab) {
    has key: str = "",
        first: int = 6,
        second: int = 6,
        by_lift: bool = False,
        tall: int = 26;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob JAIL3_STRETCHES: list[list[str]] = [
    ["checkpoint", "start"],
    ["cliff", "flow"],
    ["core", "hub"],
    ["core", "flow"],
    ["pyramid", "flow"],
    ["pyramid", "hub"],
    ["tram", "flow"],
    ["cage", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_jail3(name: str, key: str) -> Prefab;
