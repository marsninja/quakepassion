glob E2M6: str = "q1:e2m6";

glob E2M6_FOES: FoeMix = FoeMix(
    light=["monster_zombie", "monster_zombie", "monster_ogre"],
    strong=["monster_demon1"],
    heavy_light=["monster_hell_knight", "monster_ogre"],
    heavy_strong=["monster_shalrath"],
    heavy_scale=0.5,
);
def e2m6_say(build: Raising, message: str) -> Cue;
def e2m6_grate(build: Raising, x0: int, x1: int, y0: int, bottom: int, item: str);

node OublietteLedge(Prefab) {
    has high_ledge: int = 12,
        deep: int = 7,
        lifted: bool = False,
        bridge: bool = False,
        grate: bool = True,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SunkenLake(Prefab) {
    has deep: int = 7,
        isle: bool = True,
        stash: bool = True,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ChangingBridge(Prefab) {
    has deep: int = 7,
        first: int = 7,
        second: int = 7,
        lane_one: int = 8,
        lane_two: int = 9,
        upper: bool = False,
        spiky: bool = True,
        stash: bool = True,
        tall: int = 19;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CellBlock(Prefab) {
    has gallery: int = 9,
        barred: bool = True,
        bridged: bool = True,
        button_cell: int = 0,
        stash: bool = True,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DeepWell(Prefab) {
    has steps: int = 28,
        tall: int = 36;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DrownedKey(Prefab) {
    has key: str = "key_gold",
        hall_wide: int = 16,
        deep: int = 7,
        grated: bool = True,
        tall: int = 12;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DismalExit(Prefab) {
    has key: str = "",
        rafted: bool = True,
        stash: bool = True,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E2M6_STRETCHES: list[list[str]] = [
    ["ledge", "start"],
    ["lake", "flow"],
    ["bridge", "flow"],
    ["well", "flow"],
    ["cells", "hub"],
    ["lake", "hub"],
    ["cells", "flow"],
    ["drowned", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_e2m6(name: str, key: str) -> Prefab;
