glob Q3DM10: str = "q3:q3dm10",
     Q3DM10_LIGHT: list[str] = ["monster_wizard", "monster_zombie"],
     Q3DM10_HEAVY: list[str] = ["monster_shambler"];
def nameless_foe(dice: Stream, danger: float, strong: bool = False) -> str;

node NamelessHall(Prefab) {
    has apse: bool = False,
        sunk: bool = True,
        bridged: bool = False,
        east: bool = False,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node NamelessUndercroft(Prefab) {
    has lifted: bool = False,
        grates: int = 1,
        tall: int = 9;

    can choose with Lay entry;

    can rise with Raise entry;
}

node NamelessWell(Prefab) {
    has deep: int = 6,
        island: bool = False,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node NamelessNave(Prefab) {
    has spanned: bool = False,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node NamelessSpiral(Prefab) {
    has steps: int = 20,
        newel: bool = True,
        tall: int = 29;

    can choose with Lay entry;

    can rise with Raise entry;
}

node NamelessReliquary(Prefab) {
    has key: str = "key_silver",
        crypt: bool = False,
        hall_wide: int = 16,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node NamelessPortal(Prefab) {
    has key: str = "",
        upper: bool = True,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3DM10_STRETCHES: list[list[str]] = [
    ["hall", "start"],
    ["undercroft", "flow"],
    ["well", "flow"],
    ["spiral", "flow"],
    ["nave", "hub"],
    ["reliquary", "keyroom"],
    ["portal", "end"],
    ["portal", "gate"],
];
def make_q3dm10(name: str, key: str) -> Prefab;
