glob E3M6: str = "q1:e3m6";

glob E3M6_FOES: FoeMix = FoeMix(
    light=["monster_ogre", "monster_ogre", "monster_wizard"],
    strong=["monster_hell_knight"],
    heavy_light=["monster_ogre", "monster_ogre", "monster_hell_knight"],
    heavy_strong=["monster_shalrath"],
    scale=0.7,
    heavy_scale=0.3,
);
def rounds(build: Raising, kind: str, x0: float, y0: float, x1: float, y1: float, z: int);

node TormentYard(Prefab) {
    has sunk: int = 5,
        tall: int = 16,
        side: int = 14,
        climb: int = 0,
        closets: int = 2,
        quad: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TormentBridge(Prefab) {
    has deep: int = 10,
        tall: int = 12,
        island: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TrainPit(Prefab) {
    has deep: int = 9,
        tall: int = 14,
        fired: bool = False,
        riser: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SpikeCage(Prefab) {
    has gallery: int = 9,
        tall: int = 19,
        climb: int = 0,
        niche: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ButtonHall(Prefab) {
    has balcony: int = 7,
        pit: int = 6,
        tall: int = 17,
        climb: int = 0,
        alcove_x: int = 8;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TormentPillar(Prefab) {
    has key: str = "key_gold",
        hall_wide: int = 16,
        deep: int = 8,
        tall: int = 14,
        drawn_in: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TormentExit(Prefab) {
    has key: str = "",
        tall: int = 16,
        balcony: int = 7,
        shot: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E3M6_STRETCHES: list[list[str]] = [
    ["yard", "start"],
    ["bridge", "flow"],
    ["trains", "flow"],
    ["trains", "hub"],
    ["spikes", "flow"],
    ["buttons", "hub"],
    ["buttons", "flow"],
    ["pillar", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_e3m6(name: str, key: str) -> Prefab;
