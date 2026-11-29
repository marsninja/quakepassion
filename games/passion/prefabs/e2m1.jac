glob E2M1: str = "q1:e2m1";

glob E2M1_FOES: FoeMix = FoeMix(
    light=["monster_army", "monster_army", "monster_dog"],
    strong=["monster_enforcer"],
    heavy_light=["monster_enforcer", "monster_army"],
);
def laser_wall(
    build: Raising,
    cue: Cue,
    line: int,
    start: int,
    finish: int,
    high: float,
    every: int,
    direction: int,
);
def wet_niche(build: Raising, x0: int, y0: int, x1: int, y1: int, z0: int, z1: int, reward: str);
def barrier(build: Raising, long: int, wide: int, port: Port) -> Cue;

node InstallationDock(Prefab) {
    has deck: int = 6,
        tall: int = 14,
        bridged: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node FloodedTunnels(Prefab) {
    has deep: int = 8,
        tall: int = 12,
        walled: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PumpingStation(Prefab) {
    has walk: int = 8,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Sluice(Prefab) {
    has deep: int = 9,
        tall: int = 18,
        broken: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LaserCorridor(Prefab) {
    has tall: int = 12,
        jog: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node KeyLab(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        tall: int = 15,
        shot: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SlipgateBunker(Prefab) {
    has key: str = "",
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E2M1_STRETCHES: list[list[str]] = [
    ["dock", "start"],
    ["tunnels", "flow"],
    ["station", "hub"],
    ["station", "flow"],
    ["sluice", "flow"],
    ["lasers", "flow"],
    ["lab", "keyroom"],
    ["bunker", "end"],
    ["bunker", "gate"],
];
def make_e2m1(name: str, key: str) -> Prefab;
