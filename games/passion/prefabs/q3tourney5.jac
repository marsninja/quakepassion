glob Q3TOURNEY5: str = "q3:q3tourney5",
     Q3TOURNEY5_LIGHT: list[str] = ["monster_knight", "monster_zombie"],
     Q3TOURNEY5_HEAVY: list[str] = ["monster_ogre"];

glob INSTINCT_FOES: FoeMix = FoeMix(
    light=Q3TOURNEY5_LIGHT, strong=Q3TOURNEY5_HEAVY, heavy_light=Q3TOURNEY5_HEAVY, scale=0.5
);

node InstinctGate(Prefab) {
    has side: int = 0,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SunkenCourt(Prefab) {
    has pool: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PillarHall(Prefab) {
    has bx: int = 13,
        both: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node InstinctCourt(Prefab) {
    has tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node QuadShrine(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 18,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node InstinctEnd(Prefab) {
    has key: str = "",
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3TOURNEY5_STRETCHES: list[list[str]] = [
    ["gate", "start"],
    ["court", "flow"],
    ["pillars", "flow"],
    ["hub", "hub"],
    ["hub", "flow"],
    ["shrine", "keyroom"],
    ["end", "end"],
    ["end", "gate"],
];
def make_q3tourney5(name: str, key: str) -> Prefab;
