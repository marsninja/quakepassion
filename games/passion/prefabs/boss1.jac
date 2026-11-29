glob BOSS1: str = "q2:boss1";

glob BOSS1_FOES: FoeMix = FoeMix(
    light=["monster_chick", "monster_flyer", "monster_flyer"],
    strong=["monster_gladiator"],
    heavy_light=["monster_chick", "monster_gladiator"],
    scale=0.5,
);
def energy_field(
    build: Raising, cue: Cue, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float
);

node ChamberApproach(Prefab) {
    has gallery: int = 8,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GearHall(Prefab) {
    has bal: int = 8,
        top: int = 14,
        tall: int = 24;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LavaPlinths(Prefab) {
    has hops: int = 4,
        walk_side: bool = True,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node InnerChamber(Prefab) {
    has tier: int = 7,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Reliquary(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 20,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node MakronArena(Prefab) {
    has key: str = "",
        dais: int = 3,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob BOSS1_STRETCHES: list[list[str]] = [
    ["approach", "start"],
    ["gears", "flow"],
    ["plinths", "flow"],
    ["chamber", "hub"],
    ["chamber", "flow"],
    ["reliquary", "keyroom"],
    ["arena", "end"],
    ["arena", "gate"],
];
def make_boss1(name: str, key: str) -> Prefab;
