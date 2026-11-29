glob CITY1: str = "q2:city1";

glob CITY1_FOES: FoeMix = FoeMix(
    light=["monster_soldier_ss", "monster_soldier_ss", "monster_hover"],
    strong=["monster_gladiator"],
    heavy_light=["monster_soldier_ss", "monster_gladiator"],
    heavy_strong=["monster_tank_commander"],
    scale=0.5,
    heavy_scale=0.3,
);
def hover_waves(build: Raising, cue: Cue, waves: int, gap: float, spots: list[list[float]]);

node OuterCourts(Prefab) {
    has roof: int = 12,
        walk: int = 8,
        updraft: bool = False,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node WindShaft(Prefab) {
    has ledge: int = 9,
        top: int = 18,
        by_lift: bool = False,
        tall: int = 29;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CanalQuarter(Prefab) {
    has bal: int = 8,
        bridges: list[int] = [],
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node HoverCourt(Prefab) {
    has terrace: int = 6,
        upper: int = 13,
        tall: int = 24;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Rooftops(Prefab) {
    has roof_a: int = 4,
        roof_b: int = 8,
        roof_c: int = 13,
        tall: int = 24;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DataVault(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 18,
        gal: int = 7,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PalaceGate(Prefab) {
    has key: str = "",
        terrace: int = 8,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob CITY1_STRETCHES: list[list[str]] = [
    ["courts", "start"],
    ["wind", "flow"],
    ["canal", "flow"],
    ["roofs", "flow"],
    ["hovers", "hub"],
    ["canal", "hub"],
    ["vault", "keyroom"],
    ["palace", "end"],
    ["palace", "gate"],
];
def make_city1(name: str, key: str) -> Prefab;
