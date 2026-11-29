glob E4M7: str = "q1:e4m7";

glob E4M7_FOES: FoeMix = FoeMix(
    light=["monster_tarbaby", "monster_zombie", "monster_zombie"],
    strong=["monster_hell_knight"],
    heavy_light=["monster_demon1", "monster_hell_knight"],
    heavy_strong=["monster_shalrath", "monster_shambler"],
    scale=0.7,
    heavy_scale=0.3,
);
def counted_foe(
    build: Raising,
    x: float,
    y: float,
    z: int,
    kind: str,
    angle: float,
    slain: Cue,
    waits: Cue | None = None,
);

node AzureLagoon(Prefab) {
    has deep: int = 7,
        gh: int = 8,
        x0: int = 6,
        by_lift: bool = True,
        crossing: int = 0,
        secret_here: bool = True,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DrownedPassage(Prefab) {
    has near: int = 10,
        mid: int = 10,
        far: int = 10,
        slain_door: bool = True,
        shot_second: bool = True,
        breath: bool = False,
        tall: int = 12;

    can choose with Lay entry;

    can rise with Raise entry;
}

node AzureCistern(Prefab) {
    has deep: int = 7,
        gallery: int = 8,
        bridge_here: bool = True,
        by_lift: bool = True,
        tall: int = 19;

    can choose with Lay entry;

    can rise with Raise entry;
}

node VoreHall(Prefab) {
    has deep: int = 8,
        perch: int = 7,
        lane: int = 4,
        cross: int = 14,
        tall: int = 21;

    can choose with Lay entry;

    can rise with Raise entry;
}

node RisingStair(Prefab) {
    has near: int = 6,
        deep: int = 7,
        up: int = 7,
        lane: int = 5,
        shot_button: bool = True,
        alcove_here: bool = True,
        tall: int = 19;

    can choose with Lay entry;

    can rise with Raise entry;
}

node AzureIsle(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        deep: int = 6,
        gh: int = 7,
        gallery_here: bool = True,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node AzureExit(Prefab) {
    has key: str = "",
        targets: bool = True,
        spiked: bool = True,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E4M7_STRETCHES: list[list[str]] = [
    ["lagoon", "start"],
    ["drowned", "flow"],
    ["cistern", "hub"],
    ["cistern", "flow"],
    ["vores", "flow"],
    ["stair", "flow"],
    ["isle", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_e4m7(name: str, key: str) -> Prefab;
