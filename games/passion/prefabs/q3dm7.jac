glob Q3DM7: str = "q3:q3dm7",
     Q3DM7_LIGHT: list[str] = ["monster_knight", "monster_wizard"],
     Q3DM7_HEAVY: list[str] = ["monster_hell_knight"];

glob Q3DM7_FOES: FoeMix = FoeMix(
    light=Q3DM7_LIGHT, strong=Q3DM7_HEAVY, heavy_light=Q3DM7_HEAVY, scale=0.5
);
def near_door(build: Raising, x: int, y0: int, y1: int, z: int, high: int) -> Cue;

node RetributionHall(Prefab) {
    has both: bool = True,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node RetributionBasin(Prefab) {
    has ledge: int = 9,
        lifted: bool = False,
        tall: int = 19;

    can choose with Lay entry;

    can rise with Raise entry;
}

node RetributionCourt(Prefab) {
    has ups: int = 0,
        bridge: bool = True,
        tall: int = 19;

    can choose with Lay entry;

    can rise with Raise entry;
}

node RetributionDepths(Prefab) {
    has steps: int = 20,
        pad_up: bool = False,
        tall: int = 29;

    can choose with Lay entry;

    can rise with Raise entry;
}

node RetributionShrine(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 18,
        pad_up: bool = True,
        tall: int = 21;

    can choose with Lay entry;

    can rise with Raise entry;
}

node RetributionAltar(Prefab) {
    has key: str = "",
        sides: bool = False,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3DM7_STRETCHES: list[list[str]] = [
    ["hall", "start"],
    ["basin", "flow"],
    ["depths", "flow"],
    ["court", "hub"],
    ["shrine", "keyroom"],
    ["altar", "end"],
    ["altar", "gate"],
];
def make_q3dm7(name: str, key: str) -> Prefab;
