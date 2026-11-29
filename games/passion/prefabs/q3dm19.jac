glob Q3DM19: str = "q3:q3dm19",
     Q3DM19_LIGHT: list[str] = ["monster_knight", "monster_ogre"],
     Q3DM19_HEAVY: list[str] = ["monster_shalrath"];

glob APOCALYPSE_FOES: FoeMix = FoeMix(
    light=Q3DM19_LIGHT, strong=Q3DM19_HEAVY, heavy_light=Q3DM19_HEAVY, scale=0.5
);
def bobbing(
    build: Raising,
    space: Space,
    x: int,
    y: int,
    bottom: int,
    top: int,
    foot: list[int],
    head: list[int],
);
def lane_y(wide: int, flip: bool, y: int, deep: int) -> list[int];

node VoidLanding(Prefab) {
    has deep: int = 14,
        terrace_side: int = 0,
        far_z: int = 0,
        balcony: int = 10,
        bob: bool = True,
        tall: int = 21;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BobbingCrossing(Prefab) {
    has deep: int = 30,
        side: int = 0,
        high_z: int = 9,
        far_z: int = 2,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SpireStair(Prefab) {
    has steps: int = 16,
        start: int = 0,
        tall: int = 26;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ApocalypseKeep(Prefab) {
    has keep_top: int = 11,
        train_side: int = 0,
        two_pads: bool = False,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SkyAltar(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 20,
        under: int = -6,
        altar_z: int = 12,
        side: int = 0,
        bob: bool = True,
        tall: int = 23;

    can choose with Lay entry;

    can rise with Raise entry;
}

node VoidGate(Prefab) {
    has key: str = "",
        exit_z: int = 2,
        shuttle: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3DM19_STRETCHES: list[list[str]] = [
    ["landing", "start"],
    ["crossing", "flow"],
    ["spire", "flow"],
    ["keep", "hub"],
    ["keep", "flow"],
    ["altar", "keyroom"],
    ["gate", "end"],
    ["gate", "gate"],
];
def make_q3dm19(name: str, key: str) -> Prefab;
