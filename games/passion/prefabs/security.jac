glob SECURITY: str = "q2:security";

glob SECURITY_FOES: FoeMix = FoeMix(
    light=["monster_berserk", "monster_gunner", "monster_infantry"],
    strong=["monster_gladiator"],
    heavy_light=["monster_berserk", "monster_gladiator"],
    heavy_strong=["monster_tank"],
    heavy_scale=0.5,
);
def swept(build: Raising, dice: Stream, lx: int, x0: int, x1: int, ty: float) -> Cue;
def pulsing_fence(build: Raising, xs: list[float], z: int, period: float) -> list[Cue];

node GridEntry(Prefab) {
    has walk: int = 4,
        by_lift: bool = False,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LiftTower(Prefab) {
    has rise_by: int = 6,
        tall: int = 28;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LaserMaze(Prefab) {
    has walk: int = 9,
        fences: int = 3,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GridControl(Prefab) {
    has balcony: int = 9,
        from_balcony: bool = True,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node MonitorRoom(Prefab) {
    has key: str = "key_silver",
        upper: int = 6,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GridExit(Prefab) {
    has key: str = "",
        deep: int = 5,
        tall: int = 11;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob SECURITY_STRETCHES: list[list[str]] = [
    ["entry", "start"],
    ["tower", "flow"],
    ["maze", "flow"],
    ["maze", "hub"],
    ["control", "hub"],
    ["control", "flow"],
    ["monitor", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_security(name: str, key: str) -> Prefab;
