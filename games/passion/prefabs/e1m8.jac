glob E1M8: str = "q1:e1m8";

glob E1M8_FOES: FoeMix = FoeMix(
    light=["monster_ogre", "monster_knight", "monster_knight"],
    strong=["monster_ogre", "monster_shambler"],
    scale=0.3,
    flying="monster_wizard",
);
def void_pit(
    build: Raising,
    room: Space,
    x0: int,
    x1: int,
    y0: int,
    y1: int,
    depth: int,
    lift_x: int,
    lift_y: int,
);
def bare(build: Raising, room: Space, x0: int, y0: int, x1: int, y1: int, z: int);
def narrow_way(
    build: Raising,
    dice: Stream,
    x0: int,
    x1: int,
    y: int,
    z: int,
    low_y: int,
    high_y: int,
    leaps: bool,
) -> int;

node VoidLanding(Prefab) {
    has depth: int = 20,
        lane: int = 8,
        tall: int = 14,
        leaps: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Ziggurat(Prefab) {
    has tiers: int = 6,
        tall: int = 28;

    can choose with Lay entry;

    can rise with Raise entry;
}

node VertigoWalk(Prefab) {
    has depth: int = 18,
        tall: int = 18,
        upper: int = 8,
        gaps_low: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PlatShaft(Prefab) {
    has depth: int = 26,
        tall: int = 10,
        north: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SilverAltar(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 20,
        depth: int = 18,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node VoidExit(Prefab) {
    has key: str = "",
        depth: int = 18,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E1M8_STRETCHES: list[list[str]] = [
    ["landing", "start"],
    ["ziggurat", "hub"],
    ["ziggurat", "flow"],
    ["vertigo", "flow"],
    ["shaft", "flow"],
    ["altar", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_e1m8(name: str, key: str) -> Prefab;
