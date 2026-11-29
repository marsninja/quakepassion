glob Q3DM1: str = "q3:q3dm1",
     Q3DM1_LIGHT: list[str] = ["monster_knight", "monster_hell_knight"],
     Q3DM1_HEAVY: list[str] = ["monster_ogre"];

glob Q3DM1_FOES: FoeMix = FoeMix(
    light=Q3DM1_LIGHT, strong=Q3DM1_HEAVY, heavy_light=Q3DM1_HEAVY, scale=0.5
);

node GateCourt(Prefab) {
    has terrace: int = 6,
        side_stair: bool = False,
        ledge: bool = False,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GatePit(Prefab) {
    has deep: int = 6,
        cross: int = 0,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GateNave(Prefab) {
    has gallery: int = 9,
        apse: int = 4,
        up: int = 0,
        broad: bool = True,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GateCloister(Prefab) {
    has upper: int = 9,
        east: bool = False,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GateCrypt(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        crypt: int = 6,
        form: int = 0,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GateDais(Prefab) {
    has key: str = "",
        dais: int = 7,
        access: int = 0,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3DM1_STRETCHES: list[list[str]] = [
    ["court", "start"],
    ["pit", "flow"],
    ["cloister", "flow"],
    ["nave", "hub"],
    ["crypt", "keyroom"],
    ["dais", "end"],
    ["dais", "gate"],
];
def make_q3dm1(name: str, key: str) -> Prefab;
