glob Q3TOURNEY6: str = "q3:q3tourney6",
     Q3TOURNEY6_LIGHT: list[str] = ["monster_hell_knight", "monster_shalrath"],
     Q3TOURNEY6_HEAVY: list[str] = ["monster_shambler"];

glob END_FOES: FoeMix = FoeMix(
    light=Q3TOURNEY6_LIGHT, strong=Q3TOURNEY6_HEAVY, heavy_light=Q3TOURNEY6_HEAVY, scale=0.5
);
def trapdoors(build: Raising, x0: int, y0: int, x1: int, y1: int, z: int) -> Cue;

node EndPlatform(Prefab) {
    has terrace_side: int = 0,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TrapdoorBridge(Prefab) {
    has upper: bool = False,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LaunchSpire(Prefab) {
    has platform: int = 18,
        perch: bool = False,
        tall: int = 28;

    can choose with Lay entry;

    can rise with Raise entry;
}

node VoidCross(Prefab) {
    has both: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node XaeroAltar(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 20,
        side: int = 0,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node VeryEnd(Prefab) {
    has key: str = "",
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3TOURNEY6_STRETCHES: list[list[str]] = [
    ["platform", "start"],
    ["trapdoors", "flow"],
    ["launch", "flow"],
    ["cross", "hub"],
    ["cross", "flow"],
    ["altar", "keyroom"],
    ["end", "end"],
    ["end", "gate"],
];
def make_q3tourney6(name: str, key: str) -> Prefab;
