glob E1M4: str = "q1:e1m4";

glob E1M4_FOES: FoeMix = FoeMix(
    light=["monster_knight", "monster_knight"],
    strong=["monster_ogre", "monster_wizard"],
    heavy_light=["monster_knight", "monster_knight", "monster_ogre"],
    heavy_strong=["monster_ogre"],
    flying="monster_wizard",
);

node GrottoMouth(Prefab) {
    has shelf: int = 9,
        top: int = 9,
        tall: int = 20,
        lifted: bool = False,
        plunge: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node FloodedCaverns(Prefab) {
    has shore: int = 6,
        tall: int = 16,
        mode: int = 0;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TeleportGrotto(Prefab) {
    has ledge: int = 11,
        tall: int = 24,
        bridge: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SilverGrotto(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 18,
        tall: int = 18,
        raised: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node WaterfallClimb(Prefab) {
    has n: int = 7,
        tall: int = 30,
        lifted: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SecretCave(Prefab) {
    has wall_x: int = 20,
        tall: int = 15,
        island: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SunkenTunnel(Prefab) {
    has cave_a: int = 13,
        rock: int = 7,
        cave_b: int = 11,
        lane: int = 5,
        tall: int = 13,
        shelf: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GrottoExit(Prefab) {
    has key: str = "",
        ledge_x: int = 14,
        tall: int = 15,
        causeway: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E1M4_STRETCHES: list[list[str]] = [
    ["mouth", "start"],
    ["caverns", "flow"],
    ["teleports", "hub"],
    ["teleports", "flow"],
    ["silver", "keyroom"],
    ["waterfall", "flow"],
    ["secret", "flow"],
    ["tunnel", "flow"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_e1m4(name: str, key: str) -> Prefab;
