glob CITY2: str = "q2:city2";

glob CITY2_FOES: FoeMix = FoeMix(
    light=["monster_soldier_ss", "monster_berserk", "monster_floater"],
    strong=["monster_brain"],
    heavy_light=["monster_berserk", "monster_brain"],
    heavy_strong=["monster_tank_commander"],
    scale=0.5,
    heavy_scale=0.3,
);
def double_doors(build: Raising, space: Space, x0: int, y0: int, z: int, across_x: bool);
def laser_fence(build: Raising, x: float, y: float, z: int, direction: int, seconds: float) -> Cue;
def random_sparks(build: Raising, at: list[list[float]], seconds: float);

node PalaceSteps(Prefab) {
    has gate_x: int = 16,
        terrace: int = 4,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node RedField(Prefab) {
    has field_x: int = 14,
        upstairs: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Colonnade(Prefab) {
    has gal: int = 7,
        bays: int = 3,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ThroneHall(Prefab) {
    has bal: int = 7,
        dais: int = 2,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node YellowGate(Prefab) {
    has gal: int = 7,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Treasury(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        level: int = 5,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CommLaser(Prefab) {
    has key: str = "",
        gal: int = 7,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob CITY2_STRETCHES: list[list[str]] = [
    ["steps", "start"],
    ["redfield", "flow"],
    ["colonnade", "flow"],
    ["yellow", "flow"],
    ["throne", "hub"],
    ["treasury", "keyroom"],
    ["laser", "end"],
    ["laser", "gate"],
];
def make_city2(name: str, key: str) -> Prefab;
