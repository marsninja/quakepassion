glob WARE1: str = "q2:ware1";

glob WARE1_FOES: FoeMix = FoeMix(
    light=["monster_soldier_ss", "monster_soldier_light", "monster_infantry"],
    strong=["monster_gunner", "monster_berserk"],
    heavy_light=["monster_gunner", "monster_berserk"],
    heavy_strong=["monster_gladiator"],
);

node ReceivingDock(Prefab) {
    has deck: int = 8,
        deck_x: int = 12,
        deck_deep: int = 5,
        by_lift: bool = False,
        middle_belt: bool = False,
        from_deck: bool = False,
        hidden: bool = True,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ConveyorHall(Prefab) {
    has walk: int = 7,
        gantry_x: int = 14,
        by_lift: bool = False,
        from_walk: bool = False,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CraneBay(Prefab) {
    has gantry: int = 10,
        pit: int = 3,
        pit_long: int = 8,
        by_lift: bool = False,
        called: bool = False,
        from_gantry: bool = False,
        hidden: bool = True,
        tall: int = 21;

    can choose with Lay entry;

    can rise with Raise entry;
}

node FreightShaft(Prefab) {
    has drop: int = 12,
        ledge: int = 6,
        winding: bool = True,
        from_gallery: bool = False,
        tall: int = 10;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TrackPit(Prefab) {
    has near: int = 8,
        span: int = 8,
        far: int = 7,
        deep: int = 5,
        walk: int = 8,
        booth: bool = True,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CubeVault(Prefab) {
    has key: str = "key_silver",
        tower: int = 6,
        reach: int = 0,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LoadingBay(Prefab) {
    has key: str = "",
        dock: int = 4,
        by_lift: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob WARE1_STRETCHES: list[list[str]] = [
    ["dock", "start"],
    ["conveyor", "flow"],
    ["conveyor", "hub"],
    ["crane", "hub"],
    ["crane", "flow"],
    ["shaft", "flow"],
    ["tracks", "flow"],
    ["vault", "keyroom"],
    ["bay", "end"],
    ["bay", "gate"],
];
def make_ware1(name: str, key: str) -> Prefab;
