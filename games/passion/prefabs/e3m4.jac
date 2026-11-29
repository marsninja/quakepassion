glob E3M4: str = "q1:e3m4";

glob E3M4_FOES: FoeMix = FoeMix(
    light=["monster_ogre", "monster_zombie", "monster_wizard"],
    strong=["monster_ogre"],
    heavy_light=["monster_ogre", "monster_ogre"],
    heavy_strong=["monster_demon1"],
);

node DarkPier(Prefab) {
    has deep: int = 7,
        walk: int = 12,
        tall: int = 19;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ElevatorTower(Prefab) {
    has tall: int = 30;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DelightAltar(Prefab) {
    has altar: int = 9,
        deep: int = 7,
        tele: bool = True,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BlackCrossing(Prefab) {
    has deep: int = 7,
        walk: int = 12,
        tall: int = 19;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DivedVault(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 14,
        deep: int = 6,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DelightExit(Prefab) {
    has key: str = "",
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E3M4_STRETCHES: list[list[str]] = [
    ["pier", "start"],
    ["elevators", "flow"],
    ["crossing", "flow"],
    ["altar", "hub"],
    ["altar", "flow"],
    ["vault", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_e3m4(name: str, key: str) -> Prefab;
