glob JAIL4: str = "q2:jail4";

glob JAIL4_FOES: FoeMix = FoeMix(
    light=["monster_soldier_light", "monster_soldier", "monster_soldier_ss"],
    strong=["monster_gunner"],
    heavy_light=["monster_gunner", "monster_gunner"],
    heavy_strong=["monster_tank"],
    heavy_scale=0.5,
);
def barred_cells(build: Raising, dice: Stream, danger: float, xs: list[int], z: int, high: int);

node TortureEntry(Prefab) {
    has gallery: int = 6,
        rim: int = 11,
        two_stairs: bool = False,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TortureWell(Prefab) {
    has steps: int = 28,
        tall: int = 36;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ElevatorShaft(Prefab) {
    has drop: int = 20,
        start: int = 0,
        landing_y: int = 9,
        tall: int = 28;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CellTiers(Prefab) {
    has tier: int = 11,
        tall: int = 34;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Grinder(Prefab) {
    has deep: int = 7,
        booth: int = 9,
        from_booth: bool = True,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node RackChamber(Prefab) {
    has key: str = "key_silver",
        gallery: int = 6,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TortureExit(Prefab) {
    has key: str = "",
        deep: int = 8,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob JAIL4_STRETCHES: list[list[str]] = [
    ["entry", "start"],
    ["well", "flow"],
    ["elevator", "flow"],
    ["tiers", "hub"],
    ["tiers", "flow"],
    ["grinder", "flow"],
    ["grinder", "hub"],
    ["rack", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_jail4(name: str, key: str) -> Prefab;
