glob E4M5: str = "q1:e4m5";

glob E4M5_FOES: FoeMix = FoeMix(
    light=["monster_zombie", "monster_zombie", "monster_tarbaby"],
    strong=["monster_hell_knight"],
    heavy_light=["monster_hell_knight", "monster_demon1"],
    heavy_strong=["monster_shalrath"],
    heavy_scale=0.5,
);
def burst_block(build: Raising, x0: int, y0: int, face: int, cue: Cue, loose: Cue, kind: str);

node AtriumCourt(Prefab) {
    has tall: int = 20,
        fountain: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node AtriumStairs(Prefab) {
    has flight: int = 4,
        tall: int = 18,
        climb: int = 0;

    can choose with Lay entry;

    can rise with Raise entry;
}

node AtriumHall(Prefab) {
    has gallery: int = 8,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node AtriumPit(Prefab) {
    has deep: int = 12,
        tall: int = 8,
        stair_down: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LavaIsle(Prefab) {
    has key: str = "key_gold",
        hall_wide: int = 16,
        tall: int = 14,
        drawbridge: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node AtriumExit(Prefab) {
    has key: str = "",
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E4M5_STRETCHES: list[list[str]] = [
    ["court", "start"],
    ["stairs", "flow"],
    ["hall", "hub"],
    ["hall", "flow"],
    ["pit", "flow"],
    ["pit", "hub"],
    ["isle", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_e4m5(name: str, key: str) -> Prefab;
