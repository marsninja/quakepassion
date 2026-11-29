glob MINE3: str = "q2:mine3";

glob MINE3_FOES: FoeMix = FoeMix(
    light=["monster_soldier", "monster_gunner", "monster_soldier_light"],
    strong=["monster_mutant"],
    heavy_light=["monster_gunner", "monster_gladiator"],
    heavy_strong=["monster_tank", "monster_mutant"],
    scale=0.7,
    heavy_scale=0.4,
);

node DrillPlatform(Prefab) {
    has deep: int = 9,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node AccessBridge(Prefab) {
    has span: int = 11,
        deep: int = 11,
        by_stair: bool = True,
        gallery: int = 8,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ChargeChamber(Prefab) {
    has deck: int = 7,
        bridge_x: int = 14,
        floor_door: int = 10,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DrillRig(Prefab) {
    has rig: int = 8,
        way_up: int = 0,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ServiceShaft(Prefab) {
    has first: int = 8,
        second: int = 16,
        stair_up: bool = False,
        tall: int = 25;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CoreSamples(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        rack: int = 2,
        flip: bool = False,
        tall: int = 12;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DrillBreak(Prefab) {
    has key: str = "",
        tall: int = 14,
        drop: int = 4;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob MINE3_STRETCHES: list[list[str]] = [
    ["platform", "start"],
    ["bridge", "flow"],
    ["shaft", "flow"],
    ["charges", "hub"],
    ["rig", "hub"],
    ["samples", "keyroom"],
    ["drill", "end"],
    ["drill", "gate"],
];
def make_mine3(name: str, key: str) -> Prefab;
