glob E2M2: str = "q1:e2m2";

glob E2M2_FOES: FoeMix = FoeMix(
    light=["monster_knight", "monster_knight", "monster_zombie"],
    strong=["monster_ogre"],
    heavy_light=["monster_ogre", "monster_knight"],
    heavy_strong=["monster_demon1"],
);
def e2m2_reward(dice: Stream) -> str;
def merlons(
    build: Raising,
    line: int,
    start: int,
    finish: int,
    z: int,
    along_x: bool,
    gap: list[int] | None = None,
);

node CitadelApproach(Prefab) {
    has wall: int = 10,
        tall: int = 20,
        drawbridge: bool = False,
        spread: int = 5,
        hidden: bool = False,
        hide_low: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

def spiral_landing(long: int, wide: int, steps: int, landing: int) -> list[float];
def foot_clear(long: int, wide: int, steps: int, landing: int, face: int, along: float) -> bool;

node SpiralTower(Prefab) {
    has steps: int = 18,
        tall: int = 28,
        down: bool = False,
        mezz: int = -1;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CitadelCourt(Prefab) {
    has keep_top: int = 8,
        tall: int = 22,
        lifted: bool = False,
        two: bool = False,
        tele: bool = False,
        pools: bool = False,
        called: bool = False,
        hidden: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SpikeGallery(Prefab) {
    has tall: int = 15,
        walk: int = 6,
        walk_low: bool = True,
        by_button: bool = False,
        hidden: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node OgrePit(Prefab) {
    has ledge: int = 6,
        top: int = 11,
        tall: int = 22,
        descend: bool = True,
        catwalk: bool = False,
        stair_low: bool = True,
        flooded: bool = False,
        hidden: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node OgreGoldHall(Prefab) {
    has key: str = "key_gold",
        hall_wide: int = 16,
        gallery: int = 8,
        tall: int = 16,
        pit: int = 0;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CitadelSally(Prefab) {
    has key: str = "",
        tall: int = 18,
        on_wall: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E2M2_STRETCHES: list[list[str]] = [
    ["approach", "start"],
    ["tower", "flow"],
    ["court", "hub"],
    ["court", "flow"],
    ["spikes", "flow"],
    ["pit", "flow"],
    ["hall", "keyroom"],
    ["sally", "end"],
    ["sally", "gate"],
];
def make_e2m2(name: str, key: str) -> Prefab;
