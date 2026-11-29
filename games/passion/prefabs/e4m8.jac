glob E4M8: str = "q1:e4m8";

glob E4M8_FOES: FoeMix = FoeMix(
    light=["monster_zombie", "monster_zombie", "monster_ogre"],
    strong=["monster_demon1"],
    heavy_light=["monster_ogre", "monster_demon1"],
    heavy_strong=["monster_hell_knight", "monster_shambler"],
    heavy_scale=0.5,
);
def block_spans(dice: Stream, x0: int, x1: int, alley: int) -> list[list[int]];
def dead_house(build: Raising, x: int, front: int, low: bool, cue: Cue, kind: str, z: int = 0);

node CityStreet(Prefab) {
    has plaza: int = 3,
        deep: int = 5,
        roof: int = 7,
        bridge_x: int = 10,
        bridge_here: bool = True,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CityTerraces(Prefab) {
    has drop: int = 6,
        over: int = 3,
        third: int = 13,
        lift_down: bool = False,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node NamelessPlaza(Prefab) {
    has steps: int = 6,
        chamber: bool = True,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node AbyssShaft(Prefab) {
    has rungs: int = 3,
        pool_here: bool = True,
        tall: int = 12;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DeadQuarter(Prefab) {
    has trench: int = 7,
        canal: bool = False,
        bridge_here: bool = True,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node RooftopKey(Prefab) {
    has key: str = "key_gold",
        hall_wide: int = 16,
        roof: int = 7,
        shrine: bool = True,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CityExit(Prefab) {
    has key: str = "",
        temple: int = 6,
        balcony: bool = True,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E4M8_STRETCHES: list[list[str]] = [
    ["street", "start"],
    ["terraces", "flow"],
    ["plaza", "hub"],
    ["plaza", "flow"],
    ["abyss", "flow"],
    ["abyss", "hub"],
    ["quarter", "flow"],
    ["rooftop", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_e4m8(name: str, key: str) -> Prefab;
