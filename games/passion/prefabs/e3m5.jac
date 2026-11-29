glob E3M5: str = "q1:e3m5";

glob E3M5_FOES: FoeMix = FoeMix(
    light=["monster_ogre", "monster_wizard"],
    strong=["monster_hell_knight"],
    heavy_light=["monster_ogre", "monster_demon1"],
    flying="monster_wizard",
);
def same_port(a: Port, b: Port) -> bool;
def keep_run(build: Raising, space: Space, x0: int, y0: int, x1: int, y1: int, z: int);
def sealed_way(
    build: Raising, space: Space, long: int, wide: int, port: Port, opener: Cue, message: str = ""
);
def bursting(
    build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float
) -> Cue;

node TubeFoot(Prefab) {
    has gallery: int = 13,
        tall: int = 24,
        form: int = 0,
        secret_in: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node FloodedTube(Prefab) {
    has deep: int = 7,
        walk: int = 9,
        tall: int = 18,
        dive: bool = True,
        climb: int = 0,
        secret_in: bool = False,
        ambush: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node WindChamber(Prefab) {
    has low_ledge: int = 8,
        top_ledge: int = 15,
        deep: int = 6,
        tall: int = 26,
        catwalk: bool = True,
        span: bool = True,
        bars: bool = True,
        ambush: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SpikeGallery(Prefab) {
    has gallery: int = 7,
        tall: int = 16,
        climb: int = 0,
        trench: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node QuadPillar(Prefab) {
    has key: str = "key_silver",
        top: int = 9,
        deep: int = 6,
        tall: int = 19,
        form: int = 0;

    can choose with Lay entry;

    can rise with Raise entry;
}

node WindTower(Prefab) {
    has stages: int = 3,
        step_up: int = 8,
        ledge: int = 5,
        deep: int = 9,
        tall: int = 34,
        bars: bool = False;
    def ledge_span(k: int) -> list[int];
    def pad_x(k: int) -> float;

    can choose with Lay entry;

    can rise with Raise entry;
}

node WindExit(Prefab) {
    has key: str = "",
        deep: int = 14,
        form: int = 0,
        secret_in: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E3M5_STRETCHES: list[list[str]] = [
    ["foot", "start"],
    ["flooded", "flow"],
    ["chamber", "hub"],
    ["chamber", "flow"],
    ["tower", "flow"],
    ["tower", "hub"],
    ["spikes", "flow"],
    ["spikes", "hub"],
    ["pillar", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_e3m5(name: str, key: str) -> Prefab;
