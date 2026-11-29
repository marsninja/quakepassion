glob E4M1: str = "q1:e4m1";

glob E4M1_FOES: FoeMix = FoeMix(
    light=["monster_army", "monster_army", "monster_dog"],
    strong=["monster_enforcer"],
    heavy_light=["monster_enforcer", "monster_army"],
);
def drowned_alcove(build: Raising, x0: int, y0: int, x1: int, y1: int, z0: int, kind: str);

node SewerOutfall(Prefab) {
    has deep: int = 10,
        catwalk: int = 8,
        tall: int = 17,
        cx: int = 12;

    can choose with Lay entry;

    can rise with Raise entry;
}

node FloodGate(Prefab) {
    has deep: int = 10,
        deck: int = 7,
        tall: int = 15,
        two: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SewerLocks(Prefab) {
    has step_down: int = 4,
        tall: int = 14,
        riser: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SettlingTanks(Prefab) {
    has spine: int = 5,
        deep: int = 10,
        tall: int = 17,
        bridges: bool = True,
        east: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CisternDrop(Prefab) {
    has down: int = 9,
        deep: int = 9,
        tall: int = 12,
        drawn_span: bool = False,
        tele_up: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SumpKey(Prefab) {
    has key: str = "key_gold",
        hall_wide: int = 16,
        deep: int = 9,
        tall: int = 12;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SewerExit(Prefab) {
    has key: str = "",
        deep: int = 9,
        tall: int = 13;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E4M1_STRETCHES: list[list[str]] = [
    ["outfall", "start"],
    ["gate", "flow"],
    ["locks", "flow"],
    ["tanks", "hub"],
    ["tanks", "flow"],
    ["cistern", "flow"],
    ["cistern", "hub"],
    ["sump", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_e4m1(name: str, key: str) -> Prefab;
