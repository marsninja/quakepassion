import math;

glob E2M7: str = "q1:e2m7";

glob E2M7_FOES: FoeMix = FoeMix(
    light=["monster_zombie", "monster_ogre", "monster_wizard", "monster_zombie"],
    strong=["monster_hell_knight"],
    heavy_light=["monster_ogre", "monster_hell_knight"],
    heavy_strong=["monster_demon1"],
);
def e2m7_mark(build: Raising, x: float, y: float, z: float, direction: int) -> Cue;
def e2m7_plate(build: Raising, x0: float, y0: float, x1: float, y1: float, z: int) -> Cue;
def e2m7_fan(build: Raising, x: float, y: float, z: float, angles: list[float]) -> Cue;

node UnderearthCave(Prefab) {
    has shelf: int = 8,
        tall: int = 17,
        secret_nook: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ShotMarks(Prefab) {
    has gallery: int = 8,
        marks: list[int] = [],
        stash: bool = True,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SpikeRing(Prefab) {
    has gallery: int = 9,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LavaRiver(Prefab) {
    has shelf: int = 6,
        rafted: bool = False,
        stash: bool = True,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CagedKey(Prefab) {
    has key: str = "key_gold",
        hall_wide: int = 16,
        balcony: int = 7,
        lifted: bool = True,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node UnderearthExit(Prefab) {
    has key: str = "",
        shelf: int = 9,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E2M7_STRETCHES: list[list[str]] = [
    ["cave", "start"],
    ["marks", "flow"],
    ["ring", "flow"],
    ["river", "hub"],
    ["ring", "hub"],
    ["river", "flow"],
    ["cage", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_e2m7(name: str, key: str) -> Prefab;
