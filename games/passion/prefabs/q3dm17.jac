glob Q3DM17: str = "q3:q3dm17",
     Q3DM17_LIGHT: list[str] = ["monster_wizard", "monster_army"],
     Q3DM17_HEAVY: list[str] = ["monster_hell_knight"];

glob YARD_FOES: FoeMix = FoeMix(
    light=Q3DM17_LIGHT, strong=Q3DM17_HEAVY, heavy_light=Q3DM17_HEAVY, scale=0.5
);

node YardBase(Prefab) {
    has deep: int = 10,
        upper: int = 10,
        outer: int = 2,
        lip_x: int = 18,
        stair_side: int = 0,
        island: bool = False,
        long_pad: bool = False,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LongestYard(Prefab) {
    has deep: int = 10,
        lane: int = 6,
        run_z: int = 2,
        far_z: int = 2,
        cross: bool = False,
        cross_z: int = 11,
        cx: int = 19,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node RailSpire(Prefab) {
    has deep: int = 10,
        rail: int = 16,
        perch: bool = False,
        tele: bool = False,
        side: int = 0,
        tall: int = 26;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BounceIsles(Prefab) {
    has deep: int = 10,
        isles: int = 3,
        first_side: int = 0,
        catwalk: bool = False,
        far_z: int = 9,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node YardHub(Prefab) {
    has deep: int = 10,
        bridge: int = 11,
        cx: int = 17,
        island_side: int = 0,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ArmorFloat(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 20,
        deep: int = 10,
        first: int = 0,
        over: bool = False,
        tall: int = 24;

    can choose with Lay entry;

    can rise with Raise entry;
}

node VoidPortal(Prefab) {
    has key: str = "",
        deep: int = 10,
        dais: int = 5,
        stones: bool = False,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3DM17_STRETCHES: list[list[str]] = [
    ["base", "start"],
    ["yard", "flow"],
    ["spire", "flow"],
    ["isles", "flow"],
    ["hub", "hub"],
    ["float", "keyroom"],
    ["portal", "end"],
    ["portal", "gate"],
];
def make_q3dm17(name: str, key: str) -> Prefab;
