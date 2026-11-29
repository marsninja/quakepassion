glob Q3DM18: str = "q3:q3dm18",
     Q3DM18_LIGHT: list[str] = ["monster_enforcer", "monster_army"],
     Q3DM18_HEAVY: list[str] = ["monster_shambler"];

glob SPACE_FOES: FoeMix = FoeMix(
    light=Q3DM18_LIGHT, strong=Q3DM18_HEAVY, heavy_light=Q3DM18_HEAVY, scale=0.5
);

node DockingBay(Prefab) {
    has upper: int = 14,
        gallery: int = 0,
        use_lift: bool = False,
        trench: bool = False,
        tall: int = 24;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PadChamber(Prefab) {
    has upper: int = 14,
        open_side: int = 0,
        corner_pads: bool = False,
        tall: int = 24;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SpaceWalk(Prefab) {
    has deep: int = 10,
        upper: int = 9,
        upper_first: bool = False,
        twist: bool = False,
        brk: int = 16,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node QuadDais(Prefab) {
    has upper: int = 12,
        three: bool = False,
        tele: bool = True,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node RailPerch(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 18,
        upper: int = 11,
        far_ledge: bool = False,
        window: bool = False,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node AirlockPortal(Prefab) {
    has key: str = "",
        upper: int = 9,
        use_lift: bool = False,
        tall: int = 19;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3DM18_STRETCHES: list[list[str]] = [
    ["bay", "start"],
    ["chamber", "flow"],
    ["walk", "flow"],
    ["dais", "hub"],
    ["dais", "flow"],
    ["perch", "keyroom"],
    ["airlock", "end"],
    ["airlock", "gate"],
];
def make_q3dm18(name: str, key: str) -> Prefab;
