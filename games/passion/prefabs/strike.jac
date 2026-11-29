glob STRIKE: str = "q2:strike";

glob STRIKE_FOES: FoeMix = FoeMix(
    light=["monster_soldier_ss", "monster_soldier", "monster_flyer"],
    strong=["monster_soldier_ss"],
    heavy_light=["monster_soldier_ss", "monster_gunner"],
    heavy_strong=["monster_infantry"],
    scale=0.6,
);

node Landing(Prefab) {
    has deep: int = 9,
        jetty_x: int = 16,
        cliff: int = 8,
        by_lift: bool = False,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SeaCliffs(Prefab) {
    has deep: int = 9,
        ledge: int = 10,
        arch: bool = True,
        stack_x: int = 18,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Canyon(Prefab) {
    has far_path: int = 4,
        bridge_x: int = 14,
        by_lift: bool = False,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Outpost(Prefab) {
    has bunker_x: int = 10,
        bunker_y: int = 8,
        tower: bool = True,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node MarkerSite(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 24,
        by_lift: bool = False,
        jetty: bool = True,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node StrikeZone(Prefab) {
    has key: str = "",
        ledge: int = 6,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob STRIKE_STRETCHES: list[list[str]] = [
    ["landing", "start"],
    ["cliffs", "flow"],
    ["canyon", "flow"],
    ["outpost", "hub"],
    ["cliffs", "hub"],
    ["marker", "keyroom"],
    ["zone", "end"],
    ["zone", "gate"],
];
def make_strike(name: str, key: str) -> Prefab;
