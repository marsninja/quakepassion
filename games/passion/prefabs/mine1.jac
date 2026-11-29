glob MINE1: str = "q2:mine1";

glob MINE1_FOES: FoeMix = FoeMix(
    light=["monster_soldier", "monster_soldier", "monster_gunner"],
    strong=["monster_gladiator"],
    heavy_light=["monster_gunner", "monster_gladiator"],
    heavy_strong=["monster_mutant"],
    scale=0.7,
    heavy_scale=0.5,
    flying="monster_hover",
);

node ShaftFoot(Prefab) {
    has mid: int = 10,
        top: int = 19,
        stair_up: bool = True,
        tall: int = 28;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GreatLift(Prefab) {
    has up: int = 22,
        down: bool = False,
        lift_x: int = 6,
        tall: int = 30;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BlastGallery(Prefab) {
    has deck: int = 5,
        far_z: int = -5,
        fall_x: int = 14,
        house_x: int = 6,
        east_stair: bool = True,
        high_switch: bool = True,
        tall: int = 12;
    def deck_end -> int;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ValveCavern(Prefab) {
    has door_a: int = 10,
        valve_a: int = 4,
        door_b: int = 6,
        valve_b: int = 12,
        door_c: int = 10,
        valve_c: int = 16,
        foot_a: int = 6,
        shortcut: bool = False,
        lake: bool = False,
        tall: int = 19;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BarrierBridge(Prefab) {
    has near: int = 7,
        gorge: int = 13,
        far: int = 6,
        deep: int = 10,
        balcony: bool = True,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node VentControl(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 20,
        deck: int = 6,
        deep: int = 7,
        by_lift: bool = True,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ToxicExit(Prefab) {
    has key: str = "",
        gantry: int = 6,
        by_lift: bool = False,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob MINE1_STRETCHES: list[list[str]] = [
    ["foot", "start"],
    ["lift", "flow"],
    ["blast", "flow"],
    ["bridge", "flow"],
    ["valves", "hub"],
    ["lift", "hub"],
    ["vents", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_mine1(name: str, key: str) -> Prefab;
