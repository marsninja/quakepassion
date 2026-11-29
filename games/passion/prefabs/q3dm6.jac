glob Q3DM6: str = "q3:q3dm6",
     Q3DM6_LIGHT: list[str] = ["monster_ogre", "monster_army"],
     Q3DM6_HEAVY: list[str] = ["monster_demon1"];

node CampingTower(Prefab) {
    has steps: int = 16,
        tall: int = 26,
        down: bool = False,
        pad_at: int = -1;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CampingYard(Prefab) {
    has ledge: int = 16,
        low_top: int = 6,
        high_top: int = 12,
        balcony: int = 0,
        tall: int = 26;

    can choose with Lay entry;

    can rise with Raise entry;
}

node StoneBridge(Prefab) {
    has deep: int = 7,
        lane: int = 8,
        tall: int = 18,
        pool: bool = False,
        upper: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3DM6_FOES: FoeMix = FoeMix(
    light=Q3DM6_LIGHT, strong=Q3DM6_HEAVY, heavy_light=Q3DM6_HEAVY, scale=0.5
);

node LowerHall(Prefab) {
    has gallery: int = 7,
        tall: int = 15,
        side_low: bool = True,
        by_pad: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node RailLedge(Prefab) {
    has ledge: int = 12,
        tall: int = 22,
        by_pad: bool = True,
        tele: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node QuadChamber(Prefab) {
    has deep: int = 10,
        tall: int = 14,
        by_pad: bool = True,
        barred: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CampingVault(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        by_pad: bool = True,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CampingGate(Prefab) {
    has key: str = "",
        by_pad: bool = True,
        gallery_low: bool = True,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3DM6_STRETCHES: list[list[str]] = [
    ["lower", "start"],
    ["climb", "flow"],
    ["ledge", "flow"],
    ["quad", "flow"],
    ["bridge", "flow"],
    ["yard", "hub"],
    ["bridge", "hub"],
    ["vault", "keyroom"],
    ["gate", "end"],
    ["gate", "gate"],
];
def make_q3dm6(name: str, key: str) -> Prefab;
