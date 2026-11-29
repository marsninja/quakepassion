glob E3M2: str = "q1:e3m2";

glob E3M2_FOES: FoeMix = FoeMix(
    light=["monster_zombie", "monster_zombie", "monster_ogre", "monster_wizard"],
    strong=["monster_ogre"],
    heavy_light=["monster_ogre", "monster_ogre", "monster_demon1"],
    heavy_strong=["monster_demon1", "monster_shambler"],
    heavy_scale=0.7,
);
def e3m2_shot_door(
    build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float
);
def e3m2_crusher(
    build: Raising, x0: float, y0: float, x1: float, y1: float, floor: int, high: int
) -> Cue;

node ZinGate(Prefab) {
    has ledge: int = 9,
        tele: bool = True,
        stash: bool = True,
        lifted: bool = False,
        tall: int = 19;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CollapseHall(Prefab) {
    has trap: bool = True,
        tall: int = 12;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CrusherCorridor(Prefab) {
    has crushers: int = 2,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ZinHall(Prefab) {
    has balcony: int = 9,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ZinVault(Prefab) {
    has key: str = "key_gold",
        hall_wide: int = 16,
        lifted: bool = False,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ZinExit(Prefab) {
    has key: str = "",
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E3M2_STRETCHES: list[list[str]] = [
    ["gate", "start"],
    ["collapse", "flow"],
    ["crusher", "flow"],
    ["hall", "hub"],
    ["hall", "flow"],
    ["vault", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_e3m2(name: str, key: str) -> Prefab;
