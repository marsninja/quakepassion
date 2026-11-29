glob E3M7: str = "q1:e3m7";

glob E3M7_FOES: FoeMix = FoeMix(
    light=["monster_ogre", "monster_zombie", "monster_zombie"],
    strong=["monster_wizard"],
    heavy_light=["monster_ogre", "monster_hell_knight"],
    heavy_strong=["monster_shalrath"],
    heavy_scale=0.5,
);
def secret_opener(
    build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, direction: int
) -> Cue;
def relayed(build: Raising, cue: Cue, seconds: float) -> Cue;
def raised_blocks(
    build: Raising,
    dice: Stream,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    z: int,
    count: int,
    clear: list[list[int]],
);
def held_lift(build: Raising, x0: int, y0: int, x1: int, y1: int, bottom: int, top: int) -> Cue;

node HauntedFoyer(Prefab) {
    has gallery: int = 9,
        tall: int = 19,
        climb: int = 0;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DrawbridgeHall(Prefab) {
    has deep: int = 9,
        tall: int = 14,
        form: int = 0;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SlimeLifts(Prefab) {
    has walk: int = 7,
        deep: int = 7,
        tall: int = 16,
        stair_up: bool = True,
        stones: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node StairOfDoors(Prefab) {
    has ledge: int = 9,
        tall: int = 18,
        form: int = 0;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SpikeRhythm(Prefab) {
    has walk: int = 8,
        tall: int = 16,
        climb: int = 0;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PadGallery(Prefab) {
    has north: int = 6,
        east: int = 10,
        south: int = 14,
        tall: int = 23;

    can choose with Lay entry;

    can rise with Raise entry;
}

node HauntedCrypt(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        deep: int = 7,
        tall: int = 12,
        steps_up: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node HauntedExit(Prefab) {
    has key: str = "",
        tall: int = 16,
        balcony: int = 8;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E3M7_STRETCHES: list[list[str]] = [
    ["foyer", "start"],
    ["drawbridge", "flow"],
    ["slime", "flow"],
    ["slime", "hub"],
    ["stair", "flow"],
    ["stair", "hub"],
    ["spikes", "flow"],
    ["pads", "hub"],
    ["pads", "flow"],
    ["crypt", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_e3m7(name: str, key: str) -> Prefab;
