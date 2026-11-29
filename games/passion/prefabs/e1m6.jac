glob E1M6: str = "q1:e1m6";

glob E1M6_FOES: FoeMix = FoeMix(
    light=["monster_ogre", "monster_zombie", "monster_knight"],
    strong=["monster_wizard"],
    heavy_light=["monster_ogre", "monster_ogre", "monster_knight"],
    heavy_strong=["monster_demon1"],
);
def foe_cue(build: Raising, x: float, y: float, z: int, kind: str, angle: float) -> Cue;

node LavaOverlook(Prefab) {
    has top: int = 11,
        hall: int = 8,
        span: int = 15,
        far_side: int = 6,
        tall: int = 21,
        lifted: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DoorMaze(Prefab) {
    has rooms: int = 4,
        tall: int = 11,
        order: list[int] = [],
        drop: int = 0;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LavaCauseway(Prefab) {
    has ledge: int = 9,
        hw: int = 16,
        tall: int = 20,
        crossed: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SinkingStair(Prefab) {
    has depth: int = 15,
        rim: int = 4,
        tall: int = 11,
        lifted: bool = False,
        spiked: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ZombieGallery(Prefab) {
    has g: int = 12,
        hw: int = 16,
        tall: int = 21,
        plinth: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LavaKeyShrine(Prefab) {
    has key: str = "key_gold",
        hw: int = 16,
        shore: int = 8,
        tall: int = 17,
        shot: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ChthonDoor(Prefab) {
    has key: str = "",
        door_x: int = 13,
        tall: int = 24,
        deep: int = 8,
        ridden: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E1M6_STRETCHES: list[list[str]] = [
    ["overlook", "start"],
    ["causeway", "flow"],
    ["doors", "hub"],
    ["doors", "flow"],
    ["stair", "flow"],
    ["gallery", "flow"],
    ["shrine", "keyroom"],
    ["door", "end"],
    ["door", "gate"],
];
def make_e1m6(name: str, key: str) -> Prefab;
