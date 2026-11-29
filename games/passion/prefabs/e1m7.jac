glob E1M7: str = "q1:e1m7";
def e1m7_foe(dice: Stream, danger: float, heavy: bool = False) -> str;

node ChthonApproach(Prefab) {
    has a: int = 10,
        b: int = 8,
        tall: int = 26;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ChthonDescent(Prefab) {
    has n: int = 10,
        steps: int = 32,
        tall: int = 40,
        altar: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TeleportJunction(Prefab) {
    has t1: int = 10,
        t2: int = 20,
        tall: int = 28;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ElectrodeWalk(Prefab) {
    has c: int = 11,
        tall: int = 20,
        crooked: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LavaPillars(Prefab) {
    has shore: int = 5,
        tall: int = 18,
        climbing: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node RuneVault(Prefab) {
    has key: str = "key_silver",
        hw: int = 16,
        tall: int = 18,
        bridged: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ChthonArena(Prefab) {
    has key: str = "",
        ring: int = 4,
        tall: int = 26,
        paired: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E1M7_STRETCHES: list[list[str]] = [
    ["approach", "start"],
    ["descent", "flow"],
    ["junction", "hub"],
    ["electrodes", "flow"],
    ["pillars", "flow"],
    ["vault", "keyroom"],
    ["arena", "end"],
    ["arena", "gate"],
];
def make_e1m7(name: str, key: str) -> Prefab;
