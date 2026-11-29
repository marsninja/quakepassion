glob END: str = "q1:end";

glob END_FOES: FoeMix = FoeMix(
    light=["monster_wizard", "monster_wizard", "monster_demon1"],
    strong=["monster_shalrath"],
    heavy_light=["monster_demon1", "monster_demon1", "monster_shalrath"],
    heavy_strong=["monster_shambler", "monster_shalrath"],
    scale=0.3,
);
def hurt(
    build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, damage: int
);
def wall_spikes(build: Raising, cell: list[int], z: float, cue: Cue);

node PitApproach(Prefab) {
    has deep: int = 8,
        causeway: bool = True,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TeleportIslands(Prefab) {
    has two: bool = False,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ShubHall(Prefab) {
    has balcony: int = 6,
        bridged: bool = False,
        lava: bool = False,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ShamblerGate(Prefab) {
    has gallery: int = 8,
        both: bool = True,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SpikeClimb(Prefab) {
    has steps: int = 30,
        tall: int = 38;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PitKey(Prefab) {
    has key: str = "key_gold",
        hall_wide: int = 16,
        spires: int = 2,
        rung: int = 5,
        tall: int = 28;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ShubPit(Prefab) {
    has key: str = "",
        deep: int = 12,
        tall: int = 6;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob END_STRETCHES: list[list[str]] = [
    ["approach", "start"],
    ["islands", "flow"],
    ["hall", "hub"],
    ["hall", "flow"],
    ["shambler", "flow"],
    ["climb", "flow"],
    ["key", "keyroom"],
    ["pit", "end"],
    ["pit", "gate"],
];
def make_end(name: str, key: str) -> Prefab;
