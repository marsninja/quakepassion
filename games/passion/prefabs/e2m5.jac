glob E2M5: str = "q1:e2m5";

glob E2M5_FOES: FoeMix = FoeMix(
    light=["monster_ogre", "monster_ogre", "monster_wizard", "monster_hell_knight"],
    strong=["monster_hell_knight"],
    heavy_light=["monster_ogre", "monster_hell_knight"],
    heavy_strong=["monster_demon1"],
);

node ManseCourt(Prefab) {
    has porch: int = 4,
        tall: int = 20,
        canal: bool = False,
        bridged: bool = True,
        sides: bool = False,
        upper: bool = True,
        stash: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CisternDive(Prefab) {
    has deep: int = 7,
        cross: int = 0,
        gap_x: int = 12,
        grate: bool = True,
        barred: bool = True,
        lane: int = 9,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GrandStair(Prefab) {
    has deep: int = 9,
        tall: int = 12,
        switchback: bool = False,
        channel: bool = True,
        bridged: bool = True,
        stash: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SanctumTerraces(Prefab) {
    has first: int = 5,
        second: int = 11,
        gallery: bool = True,
        lifted: bool = False,
        sealed: bool = True,
        tall: int = 24;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GoldSpire(Prefab) {
    has key: str = "key_gold",
        hall_wide: int = 15,
        steps: int = 12,
        needle: bool = False,
        pooled: bool = True,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ManseExit(Prefab) {
    has key: str = "",
        deep: int = 7,
        lifted: bool = False,
        moat: bool = True,
        stash: bool = True,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E2M5_STRETCHES: list[list[str]] = [
    ["court", "start"],
    ["cistern", "flow"],
    ["stair", "flow"],
    ["terraces", "hub"],
    ["cistern", "hub"],
    ["terraces", "flow"],
    ["spire", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_e2m5(name: str, key: str) -> Prefab;
