glob Q3DM12: str = "q3:q3dm12",
     Q3DM12_LIGHT: list[str] = ["monster_enforcer", "monster_ogre"],
     Q3DM12_HEAVY: list[str] = ["monster_demon1"];

glob DRED_FOES: FoeMix = FoeMix(
    light=Q3DM12_LIGHT, strong=Q3DM12_HEAVY, heavy_light=Q3DM12_HEAVY, scale=0.5
);

node DredGate(Prefab) {
    has part: int = 8,
        padded: bool = False,
        gangways: int = 1,
        crane: int = 16,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DredLavaPit(Prefab) {
    has north: bool = False,
        padded: bool = True,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DredPumpRoom(Prefab) {
    has lifted: bool = False,
        sump: bool = True,
        doors: bool = True,
        tall: int = 9;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DredFurnace(Prefab) {
    has bridged: bool = False,
        pools: int = 2,
        tall: int = 25;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DredVault(Prefab) {
    has key: str = "key_silver",
        pillar: bool = True,
        hall_wide: int = 16,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DredExit(Prefab) {
    has key: str = "",
        padded: bool = False,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3DM12_STRETCHES: list[list[str]] = [
    ["gate", "start"],
    ["lavapit", "flow"],
    ["pumps", "flow"],
    ["furnace", "hub"],
    ["lavapit", "hub"],
    ["vault", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_q3dm12(name: str, key: str) -> Prefab;
