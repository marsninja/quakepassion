glob Q3DM13: str = "q3:q3dm13",
     Q3DM13_LIGHT: list[str] = ["monster_dog", "monster_ogre"],
     Q3DM13_HEAVY: list[str] = ["monster_shambler"];
def lost_foe(dice: Stream, danger: float, strong: bool = False) -> str;

node LostCourt(Prefab) {
    has aqueduct: int = 10,
        walk: bool = False,
        sunk: bool = True,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LostCistern(Prefab) {
    has lifted: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LostTower(Prefab) {
    has well: bool = True,
        lifted: bool = False,
        warp: bool = True,
        tall: int = 25;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LostTemple(Prefab) {
    has broken: bool = True,
        tall: int = 25;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LostShrine(Prefab) {
    has key: str = "key_silver",
        cistern: bool = False,
        hall_wide: int = 16,
        tall: int = 21;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LostGate(Prefab) {
    has key: str = "",
        padded: bool = False,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3DM13_STRETCHES: list[list[str]] = [
    ["court", "start"],
    ["cistern", "flow"],
    ["tower", "flow"],
    ["temple", "hub"],
    ["shrine", "keyroom"],
    ["gate", "end"],
    ["gate", "gate"],
];
def make_q3dm13(name: str, key: str) -> Prefab;
