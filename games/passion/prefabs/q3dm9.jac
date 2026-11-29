glob Q3DM9: str = "q3:q3dm9",
     Q3DM9_LIGHT: list[str] = ["monster_knight", "monster_ogre"],
     Q3DM9_HEAVY: list[str] = ["monster_hell_knight"];

glob KEEP_FOES: FoeMix = FoeMix(
    light=Q3DM9_LIGHT, strong=Q3DM9_HEAVY, heavy_light=Q3DM9_HEAVY, scale=0.5
);

node KeepGatehouse(Prefab) {
    has gallery: int = 9,
        both: bool = False,
        padded: bool = False,
        well: bool = True,
        span_x: int = 12,
        bay1: int = 9,
        bay2: int = 18,
        tall: int = 46;

    can choose with Lay entry;

    can rise with Raise entry;
}

node KeepPit(Prefab) {
    has deep: int = 12,
        shelf: int = 0,
        crossing: int = 0,
        ring: bool = False,
        tall: int = 46;

    can choose with Lay entry;

    can rise with Raise entry;
}

node KeepTrench(Prefab) {
    has trench: int = 9,
        grand: bool = True,
        lava: bool = True,
        bridges: int = 1,
        tall: int = 46;

    can choose with Lay entry;

    can rise with Raise entry;
}

node KeepCourt(Prefab) {
    has tower: int = 10,
        padded: bool = False,
        pit: bool = True,
        tall: int = 48;

    can choose with Lay entry;

    can rise with Raise entry;
}

node KeepReliquary(Prefab) {
    has key: str = "key_silver",
        crypt: bool = False,
        hall_wide: int = 16,
        spire: int = 12,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node KeepBattlements(Prefab) {
    has key: str = "",
        wall_high: int = 9,
        padded: bool = False,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3DM9_STRETCHES: list[list[str]] = [
    ["gatehouse", "start"],
    ["pit", "flow"],
    ["trench", "flow"],
    ["court", "hub"],
    ["pit", "hub"],
    ["reliquary", "keyroom"],
    ["battlements", "end"],
    ["battlements", "gate"],
];
def make_q3dm9(name: str, key: str) -> Prefab;
