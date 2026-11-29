glob Q3DM16: str = "q3:q3dm16",
     Q3DM16_LIGHT: list[str] = ["monster_army", "monster_wizard"],
     Q3DM16_HEAVY: list[str] = ["monster_ogre"];

glob BOUNCE_FOES: FoeMix = FoeMix(
    light=Q3DM16_LIGHT, strong=Q3DM16_HEAVY, heavy_light=Q3DM16_HEAVY, scale=0.5
);

node BounceLanding(Prefab) {
    has bridged: bool = False,
        ledges: bool = True,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BounceSteps(Prefab) {
    has long_pad: bool = True,
        perch: bool = False,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BounceRing(Prefab) {
    has both: bool = True,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BounceArena(Prefab) {
    has padded: bool = False,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BounceVault(Prefab) {
    has key: str = "key_silver",
        tower: bool = False,
        hall_wide: int = 16,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BounceExit(Prefab) {
    has key: str = "",
        zig: bool = False,
        long_pad: bool = False,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3DM16_STRETCHES: list[list[str]] = [
    ["landing", "start"],
    ["steps", "flow"],
    ["ring", "flow"],
    ["arena", "hub"],
    ["vault", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_q3dm16(name: str, key: str) -> Prefab;
