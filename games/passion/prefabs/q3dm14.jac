glob Q3DM14: str = "q3:q3dm14",
     Q3DM14_LIGHT: list[str] = ["monster_knight", "monster_zombie"],
     Q3DM14_HEAVY: list[str] = ["monster_hell_knight"];

glob GRIM_FOES: FoeMix = FoeMix(
    light=Q3DM14_LIGHT, strong=Q3DM14_HEAVY, heavy_light=Q3DM14_HEAVY, scale=0.5
);

node GrimHall(Prefab) {
    has stairway: bool = False,
        vestibule: bool = True,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GrimShaft(Prefab) {
    has bobbing: bool = True,
        lava: bool = True,
        tall: int = 10;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GrimCells(Prefab) {
    has doors: bool = True,
        tall: int = 9;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GrimUndercroft(Prefab) {
    has bridged: bool = True,
        lifted: bool = False,
        tall: int = 12;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GrimOubliette(Prefab) {
    has key: str = "key_silver",
        bobbing: bool = True,
        hall_wide: int = 16,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GrimGate(Prefab) {
    has key: str = "",
        bobbing: bool = False,
        tall: int = 12;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3DM14_STRETCHES: list[list[str]] = [
    ["hall", "start"],
    ["shaft", "flow"],
    ["cells", "flow"],
    ["undercroft", "hub"],
    ["oubliette", "keyroom"],
    ["gate", "end"],
    ["gate", "gate"],
];
def make_q3dm14(name: str, key: str) -> Prefab;
