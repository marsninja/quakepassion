glob FACT2: str = "q2:fact2";

glob FACT2_FOES: FoeMix = FoeMix(
    light=["monster_soldier_light", "monster_soldier_ss", "monster_gunner"],
    strong=["monster_infantry"],
    heavy_light=["monster_gunner", "monster_parasite"],
    heavy_strong=["monster_gladiator", "monster_tank"],
    scale=0.7,
    heavy_scale=0.4,
);
def hooks(build: Raising, x0: float, x1: float, y: float, z: float, count: int);
def steam(build: Raising, points: list[list[float]], direction: int);

node PlantGate(Prefab) {
    has deck: int = 7,
        by_lift: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GrinderPit(Prefab) {
    has deep: int = 5,
        deck: int = 7,
        rising: bool = True,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ControlTower(Prefab) {
    has tower: int = 7,
        way_up: int = 0,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node HookLine(Prefab) {
    has deck: int = 6,
        presses: int = 3,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PlantVault(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        tall: int = 12;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DoorCorridor(Prefab) {
    has key: str = "",
        tall: int = 11;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob FACT2_STRETCHES: list[list[str]] = [
    ["gate", "start"],
    ["grinder", "flow"],
    ["line", "flow"],
    ["tower", "hub"],
    ["vault", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_fact2(name: str, key: str) -> Prefab;
