glob E4M3: str = "q1:e4m3";

glob E4M3_FOES: FoeMix = FoeMix(
    light=["monster_zombie", "monster_zombie", "monster_knight"],
    strong=["monster_wizard"],
    heavy_light=["monster_knight", "monster_ogre"],
    heavy_strong=["monster_demon1", "monster_tarbaby"],
);
def false_wall(
    build: Raising,
    space: Space,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    z: int,
    high: int,
    closet: list[int],
    kind: str,
);
def wave(
    build: Raising,
    cue: Cue,
    seconds: float,
    kinds: list[str],
    spots: list[list[int]],
    lands: list[list[float]],
);

node ShrineCourt(Prefab) {
    has plinth: int = 3,
        tall: int = 20,
        window: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ZombieCrypts(Prefab) {
    has tall: int = 11,
        gallery: int = 7;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ElderNave(Prefab) {
    has gallery: int = 6,
        altar: int = 3,
        tall: int = 20,
        climb: int = 0,
        font: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CountedArena(Prefab) {
    has sunk: int = 4,
        tall: int = 16,
        count: int = 3,
        flooded: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GuardianCage(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ShrineExit(Prefab) {
    has key: str = "",
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E4M3_STRETCHES: list[list[str]] = [
    ["court", "start"],
    ["crypts", "flow"],
    ["nave", "hub"],
    ["nave", "flow"],
    ["arena", "flow"],
    ["arena", "hub"],
    ["cage", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_e4m3(name: str, key: str) -> Prefab;
