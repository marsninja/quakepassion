glob Q3DM8: str = "q3:q3dm8",
     Q3DM8_LIGHT: list[str] = ["monster_zombie", "monster_wizard"],
     Q3DM8_HEAVY: list[str] = ["monster_ogre"];

glob Q3DM8_FOES: FoeMix = FoeMix(
    light=Q3DM8_LIGHT, strong=Q3DM8_HEAVY, heavy_light=Q3DM8_HEAVY, scale=0.5
);

node AbbeyGate(Prefab) {
    has access: int = 0,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node AbbeyNave(Prefab) {
    has nave: int = 2,
        pads: int = 1,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node AbbeyCrossing(Prefab) {
    has both: bool = True,
        climbed: bool = False,
        tall: int = 28;

    can choose with Lay entry;

    can rise with Raise entry;
}

node AbbeyCrypt(Prefab) {
    has deep: int = 12,
        down: int = 0,
        tall: int = 12;

    can choose with Lay entry;

    can rise with Raise entry;
}

node AbbeyBelfry(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        steps: int = 20,
        pads: bool = False,
        tall: int = 29;

    can choose with Lay entry;

    can rise with Raise entry;
}

node AbbeyChoir(Prefab) {
    has key: str = "",
        climb: int = 0,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3DM8_STRETCHES: list[list[str]] = [
    ["gate", "start"],
    ["nave", "flow"],
    ["crypt", "flow"],
    ["crossing", "hub"],
    ["belfry", "keyroom"],
    ["choir", "end"],
    ["choir", "gate"],
];
def make_q3dm8(name: str, key: str) -> Prefab;
