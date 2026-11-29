glob E3M3: str = "q1:e3m3";

glob E3M3_FOES: FoeMix = FoeMix(
    light=["monster_zombie", "monster_ogre", "monster_wizard", "monster_zombie"],
    strong=["monster_hell_knight"],
    heavy_light=["monster_hell_knight", "monster_ogre"],
    heavy_strong=["monster_demon1"],
);
def e3m3_timed(
    build: Raising, x0: float, y0: float, x1: float, y1: float, z: int, high: int, seconds: int
) -> Cue;
def e3m3_floor_spikes(build: Raising, spots: list[list[float]], z: int) -> Cue;

node TombFacade(Prefab) {
    has plinth: int = 3,
        stash: bool = True,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TimedGate(Prefab) {
    has stones: bool = True,
        walk: bool = True,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SpikeHall(Prefab) {
    has gallery: int = 12,
        deep: int = 7,
        tall: int = 21;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TombNave(Prefab) {
    has gallery: int = 9,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TeleportMaze(Prefab) {
    has lava: bool = True,
        tall: int = 13;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SilverSepulchre(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        ledge: int = 8,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TombExit(Prefab) {
    has key: str = "",
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E3M3_STRETCHES: list[list[str]] = [
    ["facade", "start"],
    ["gate", "flow"],
    ["spikes", "flow"],
    ["maze", "flow"],
    ["nave", "hub"],
    ["nave", "flow"],
    ["sepulchre", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_e3m3(name: str, key: str) -> Prefab;
