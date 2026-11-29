glob Q3DM2: str = "q3:q3dm2",
     Q3DM2_LIGHT: list[str] = ["monster_knight", "monster_zombie"],
     Q3DM2_HEAVY: list[str] = ["monster_hell_knight"],
     Q3DM2_ROOFS: int = 11;

glob Q3DM2_FOES: FoeMix = FoeMix(
    light=Q3DM2_LIGHT, strong=Q3DM2_HEAVY, heavy_light=Q3DM2_HEAVY, scale=0.5
);

node PainGate(Prefab) {
    has down: int = 0,
        walk: int = 0,
        tall: int = 10;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PainLifts(Prefab) {
    has balcony: int = 9,
        form: int = 0,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PainPit(Prefab) {
    has down: int = 0,
        bridge: bool = True,
        tall: int = 10;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PainHalls(Prefab) {
    has lift_far: bool = False,
        tall: int = 10;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PainCells(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 23,
        form: int = 0,
        tall: int = 31;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PainAltar(Prefab) {
    has key: str = "",
        down: int = 0,
        tall: int = 9;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3DM2_STRETCHES: list[list[str]] = [
    ["gate", "start"],
    ["lifts", "flow"],
    ["halls", "flow"],
    ["pit", "hub"],
    ["cells", "keyroom"],
    ["altar", "end"],
    ["altar", "gate"],
];
def make_q3dm2(name: str, key: str) -> Prefab;
