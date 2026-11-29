glob E3M1: str = "q1:e3m1";

glob E3M1_FOES: FoeMix = FoeMix(
    light=["monster_army", "monster_army", "monster_dog"],
    strong=["monster_enforcer"],
    heavy_light=["monster_enforcer", "monster_army"],
);
def e3m1_slam(build: Raising, x0: float, y0: float, x1: float, y1: float, z: int, high: int);
def e3m1_rescue(
    build: Raising,
    x0: float,
    y0: float,
    z0: float,
    x1: float,
    y1: float,
    z1: float,
    tx: float,
    ty: float,
    tz: int,
    angle: float,
);

node TerminationEntry(Prefab) {
    has deck: int = 9,
        cross: int = 0,
        stairs: bool = True,
        nook: bool = True,
        high_walk: bool = False,
        slime: int = 7,
        tall: int = 19;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SlimeWorks(Prefab) {
    has gallery: int = 9,
        layout: int = 0,
        tele: bool = True,
        stash: bool = True,
        slime: int = 6,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CrusherHall(Prefab) {
    has stairs: bool = True,
        pit_top: int = 15,
        tall: int = 9;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TeleportRelay(Prefab) {
    has river: int = 7,
        slime: int = 7,
        ledge: bool = True,
        bridged: bool = False,
        stash: bool = True,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GoldTerminal(Prefab) {
    has key: str = "key_gold",
        hall_wide: int = 16,
        balcony: bool = True,
        slime: int = 7,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TerminationExit(Prefab) {
    has key: str = "",
        gallery: bool = True,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E3M1_STRETCHES: list[list[str]] = [
    ["entry", "start"],
    ["works", "hub"],
    ["works", "flow"],
    ["crusher", "flow"],
    ["relay", "flow"],
    ["relay", "hub"],
    ["terminal", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_e3m1(name: str, key: str) -> Prefab;
