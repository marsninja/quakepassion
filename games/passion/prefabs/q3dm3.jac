glob Q3DM3: str = "q3:q3dm3",
     Q3DM3_LIGHT: list[str] = ["monster_ogre", "monster_knight"],
     Q3DM3_HEAVY: list[str] = ["monster_demon1"],
     Q3DM3_HIGH: int = 7,
     Q3DM3_SKY: int = 40;

glob Q3DM3_FOES: FoeMix = FoeMix(
    light=Q3DM3_LIGHT, strong=Q3DM3_HEAVY, heavy_light=Q3DM3_HEAVY, scale=0.5
);

node DeathGate(Prefab) {
    has sides: bool = False,
        access: int = 0,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DeathTerraces(Prefab) {
    has step_up: int = 3,
        ledge: bool = False,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DeathRing(Prefab) {
    has sides: list[int] = [],
        ups: int = 0,
        bridge: bool = True,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DeathCrossing(Prefab) {
    has low_bridge: bool = True,
        both: bool = True,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DeathPillar(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 18,
        bridges: int = 2,
        lifted: bool = False,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DeathArena(Prefab) {
    has key: str = "",
        sides: bool = False,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3DM3_STRETCHES: list[list[str]] = [
    ["gate", "start"],
    ["terraces", "flow"],
    ["crossing", "flow"],
    ["ring", "hub"],
    ["pillar", "keyroom"],
    ["arena", "end"],
    ["arena", "gate"],
];
def make_q3dm3(name: str, key: str) -> Prefab;
