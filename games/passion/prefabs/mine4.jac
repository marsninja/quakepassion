glob MINE4: str = "q2:mine4";

glob MINE4_FOES: FoeMix = FoeMix(
    light=["monster_gunner", "monster_floater", "monster_soldier"],
    strong=["monster_floater"],
    heavy_light=["monster_gunner", "monster_floater"],
    heavy_strong=["monster_tank"],
    scale=0.7,
    heavy_scale=0.3,
);
def rock_fall(build: Raising, x: int, y: int, z: int, size: int) -> Cue;

node LowerLanding(Prefab) {
    has drop: int = 10,
        landing: int = 10,
        tall: int = 12;

    can choose with Lay entry;

    can rise with Raise entry;
}

node FloodedGallery(Prefab) {
    has deep: int = 5,
        tall: int = 13;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CaveIn(Prefab) {
    has under: int = 10,
        by_lift: bool = False,
        tall: int = 9;

    can choose with Lay entry;

    can rise with Raise entry;
}

node OreCrusher(Prefab) {
    has deck: int = 6,
        presses: int = 3,
        tall: int = 13;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LavaCavern(Prefab) {
    has walk: int = 3,
        upper: int = 9,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node OreVault(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        vault: int = 3,
        tall: int = 12;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LiftCage(Prefab) {
    has key: str = "",
        upper: int = 12,
        tall: int = 21;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob MINE4_STRETCHES: list[list[str]] = [
    ["landing", "start"],
    ["gallery", "flow"],
    ["cavein", "flow"],
    ["crusher", "flow"],
    ["lava", "hub"],
    ["crusher", "hub"],
    ["vault", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_mine4(name: str, key: str) -> Prefab;
