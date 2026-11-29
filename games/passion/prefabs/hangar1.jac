glob HANGAR1: str = "q2:hangar1";

glob HANGAR1_FOES: FoeMix = FoeMix(
    light=["monster_infantry", "monster_infantry", "monster_gunner"],
    strong=["monster_gunner"],
    heavy_light=["monster_infantry", "monster_gunner"],
    heavy_strong=["monster_tank"],
    scale=0.6,
    heavy_scale=0.3,
    flying="monster_flyer",
    flying_other="monster_hover",
    flying_odds=0.7,
);
def closing_door(
    build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, direction: int
) -> Cue;

node HangarApron(Prefab) {
    has balcony: int = 9,
        tall: int = 22,
        pads: int = 2;

    can choose with Lay entry;

    can rise with Raise entry;
}

node FloodedSump(Prefab) {
    has tall: int = 14,
        wall_x: int = 14,
        catwalk: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BayHangar(Prefab) {
    has gantry: int = 14,
        tall: int = 26,
        both: bool = True,
        climb_stair: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LaserTunnel(Prefab) {
    has duct: int = 9,
        tall: int = 16,
        draught: bool = True,
        fences: int = 3;

    can choose with Lay entry;

    can rise with Raise entry;
}

node HangarControl(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 18,
        deck: int = 6,
        climb_lift: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BayDoor(Prefab) {
    has key: str = "",
        tall: int = 22,
        shot: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob HANGAR1_STRETCHES: list[list[str]] = [
    ["apron", "start"],
    ["sump", "flow"],
    ["tunnel", "flow"],
    ["bay", "hub"],
    ["tunnel", "hub"],
    ["control", "keyroom"],
    ["door", "end"],
    ["door", "gate"],
];
def make_hangar1(name: str, key: str) -> Prefab;
