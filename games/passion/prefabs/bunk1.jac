glob BUNK1: str = "q2:bunk1";

glob BUNK1_FOES: FoeMix = FoeMix(
    light=["monster_soldier", "monster_soldier_ss", "monster_soldier_light"],
    strong=["monster_berserk", "monster_infantry"],
    heavy_light=["monster_berserk", "monster_soldier_ss"],
    heavy_strong=["monster_gladiator"],
);
def crates(build: Raising, dice: Stream, spots: list[list[int]], z: int);
def ammo_crates(build: Raising, spots: list[list[int]], z: int);
def locker(build: Raising, x: int, y: int, face: int, z: int, item: str);

node LoadingDock(Prefab) {
    has dock: int = 4,
        gantry: int = 9,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CrateStacks(Prefab) {
    has top: int = 9,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CargoLifts(Prefab) {
    has mezzanine: int = 8,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SubBasement(Prefab) {
    has deep: int = 8,
        wall_button: bool = False,
        tall: int = 12;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ArmoryVault(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        tall: int = 12;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DepotExit(Prefab) {
    has key: str = "",
        dock: int = 4,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob BUNK1_STRETCHES: list[list[str]] = [
    ["dock", "start"],
    ["crates", "flow"],
    ["lifts", "hub"],
    ["lifts", "flow"],
    ["basement", "flow"],
    ["armory", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_bunk1(name: str, key: str) -> Prefab;
