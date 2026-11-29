glob BOSS2: str = "q2:boss2";

glob BOSS2_FOES: FoeMix = FoeMix(
    light=["monster_chick", "monster_gunner", "monster_gladiator"],
    strong=["monster_gladiator"],
    heavy_light=["monster_gladiator", "monster_chick"],
    heavy_strong=["monster_tank"],
    scale=0.4,
    heavy_scale=0.3,
);

node ShowdownGate(Prefab) {
    has gantry: int = 9,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ShowdownRamp(Prefab) {
    has steps: int = 20,
        tall: int = 30;

    can choose with Lay entry;

    can rise with Raise entry;
}

node MakersGallery(Prefab) {
    has bal: int = 8,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ShowdownTiers(Prefab) {
    has drop: int = 3,
        gantry: int = 9,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node MakronLair(Prefab) {
    has gal: int = 9,
        dais: int = 3,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ShowdownSanctum(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        upper: int = 6,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PodBay(Prefab) {
    has key: str = "",
        pods: int = 3,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob BOSS2_STRETCHES: list[list[str]] = [
    ["gate", "start"],
    ["ramp", "flow"],
    ["gallery", "flow"],
    ["lair", "flow"],
    ["tiers", "hub"],
    ["lair", "hub"],
    ["sanctum", "keyroom"],
    ["pods", "end"],
    ["pods", "gate"],
];
def make_boss2(name: str, key: str) -> Prefab;
