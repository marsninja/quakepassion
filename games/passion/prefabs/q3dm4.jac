glob Q3DM4: str = "q3:q3dm4",
     Q3DM4_LIGHT: list[str] = ["monster_zombie", "monster_ogre"],
     Q3DM4_HEAVY: list[str] = ["monster_hell_knight"];

glob Q3DM4_FOES: FoeMix = FoeMix(
    light=Q3DM4_LIGHT, strong=Q3DM4_HEAVY, heavy_light=Q3DM4_HEAVY, scale=0.5
);

node ManyGate(Prefab) {
    has down: int = 0,
        pits: int = 2,
        walk: bool = False,
        tall: int = 10;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ManyDeathsPit(Prefab) {
    has deep: int = 8,
        channels: int = 1,
        teleport: bool = True,
        tall: int = 12;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ManyTower(Prefab) {
    has top: int = 11,
        access: int = 0,
        tall: int = 21;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ManyClimb(Prefab) {
    has thrown: bool = False,
        tall: int = 42;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ManyForge(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 18,
        cross: int = 0,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ManyAltar(Prefab) {
    has key: str = "",
        cross: int = 0,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3DM4_STRETCHES: list[list[str]] = [
    ["gate", "start"],
    ["pit", "flow"],
    ["climb", "flow"],
    ["tower", "hub"],
    ["forge", "keyroom"],
    ["altar", "end"],
    ["altar", "gate"],
];
def make_q3dm4(name: str, key: str) -> Prefab;
