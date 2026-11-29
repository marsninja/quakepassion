glob E4M2: str = "q1:e4m2";

glob E4M2_FOES: FoeMix = FoeMix(
    light=["monster_knight", "monster_knight", "monster_ogre"],
    strong=["monster_hell_knight"],
    heavy_light=["monster_ogre", "monster_hell_knight"],
    heavy_strong=["monster_shalrath"],
    heavy_scale=0.5,
);
def shot_door(build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float);
def build_burst(build: Raising, at: int, side: int, z: int) -> dict[str, str];
def shot_closet(
    build: Raising,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    z: int,
    door: list[int],
    direction: int,
    kind: str,
);

node DespairTower(Prefab) {
    has steps: int = 24,
        tall: int = 32,
        cages: int = 3,
        window: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DespairTeleports(Prefab) {
    has rise_by: int = 6,
        tall: int = 26;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DespairHall(Prefab) {
    has gallery: int = 6,
        tall: int = 18,
        held: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ShotGates(Prefab) {
    has gallery: int = 12,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DespairSummit(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        steps: int = 9,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DespairExit(Prefab) {
    has key: str = "",
        deep: int = 8,
        tall: int = 12,
        bridged: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E4M2_STRETCHES: list[list[str]] = [
    ["tower", "start"],
    ["teleports", "flow"],
    ["hall", "hub"],
    ["hall", "flow"],
    ["gates", "flow"],
    ["gates", "hub"],
    ["summit", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_e4m2(name: str, key: str) -> Prefab;
