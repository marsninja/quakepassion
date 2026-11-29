glob HANGAR2: str = "q2:hangar2";

glob HANGAR2_FOES: FoeMix = FoeMix(
    light=["monster_gunner", "monster_gunner", "monster_hover"],
    strong=["monster_berserk"],
    heavy_light=["monster_berserk", "monster_gunner"],
    heavy_strong=["monster_brain"],
    scale=0.6,
    heavy_scale=0.4,
);

node FanHall(Prefab) {
    has booth: int = 6,
        drop: int = 12,
        tall: int = 17,
        winding: bool = False,
        pit_x: int = 20,
        well: int = 6,
        well_y: int = 3;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BlastPens(Prefab) {
    has mez: int = 7,
        side: int = 16,
        catwalk: bool = True,
        walk_x: int = 14,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TurbineShaft(Prefab) {
    has top: int = 12,
        updraft: bool = True,
        hub_x: int = 6,
        tall: int = 21;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LowerWorks(Prefab) {
    has walk: int = 7,
        deep: int = 5,
        tall: int = 18,
        foot_x: int = 14,
        walks: list[int] = [],
        nook: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GiantLift(Prefab) {
    has drop: int = 15,
        gallery: bool = True,
        tall: int = 10;

    can choose with Lay entry;

    can rise with Raise entry;
}

node HangarBay(Prefab) {
    has gallery: int = 10,
        roof: int = 5,
        ship_x: int = 10,
        ship_y: int = 9,
        walk_x: int = 18,
        lifts: bool = True,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node HangarControl(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        level: int = 6,
        by_lift: bool = False,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SurfaceExit(Prefab) {
    has key: str = "",
        climb: int = 12,
        winding: bool = True,
        tall: int = 24;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob HANGAR2_STRETCHES: list[list[str]] = [
    ["fans", "start"],
    ["pens", "flow"],
    ["turbine", "flow"],
    ["works", "flow"],
    ["works", "hub"],
    ["lift", "flow"],
    ["bay", "hub"],
    ["control", "keyroom"],
    ["surface", "end"],
    ["surface", "gate"],
];
def make_hangar2(name: str, key: str) -> Prefab;
