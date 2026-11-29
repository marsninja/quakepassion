glob Q3TOURNEY1: str = "q3:q3tourney1",
     Q3TOURNEY1_LIGHT: list[str] = ["monster_army", "monster_enforcer"],
     Q3TOURNEY1_HEAVY: list[str] = ["monster_ogre"];

glob STATION_FOES: FoeMix = FoeMix(
    light=Q3TOURNEY1_LIGHT, strong=Q3TOURNEY1_HEAVY, heavy_light=Q3TOURNEY1_HEAVY, scale=0.5
);

node ControlRoom(Prefab) {
    has mezz: int = 6,
        side: int = 0,
        use_lift: bool = False,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PowerCore(Prefab) {
    has ring: int = 6,
        stair_wall: bool = False,
        bridge_side: bool = False,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ConduitTrench(Prefab) {
    has trench: int = 7,
        gantry: bool = False,
        gx: int = 16,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TurbineHall(Prefab) {
    has gantry: int = 7,
        gx: int = 16,
        corner: int = 0,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TransformerVault(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 18,
        dais: int = 6,
        use_lift: bool = False,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ReactorGate(Prefab) {
    has key: str = "",
        both: bool = False,
        gallery: int = 6,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3TOURNEY1_STRETCHES: list[list[str]] = [
    ["control", "start"],
    ["core", "flow"],
    ["trench", "flow"],
    ["turbines", "hub"],
    ["turbines", "flow"],
    ["vault", "keyroom"],
    ["reactor", "end"],
    ["reactor", "gate"],
];
def make_q3tourney1(name: str, key: str) -> Prefab;
