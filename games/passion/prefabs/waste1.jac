glob WASTE1: str = "q2:waste1";

glob WASTE1_FOES: FoeMix = FoeMix(
    light=["monster_soldier", "monster_gunner", "monster_chick"],
    strong=["monster_berserk"],
    heavy_light=["monster_gunner", "monster_berserk"],
    heavy_strong=["monster_tank"],
    scale=0.6,
    heavy_scale=0.3,
    flying="monster_hover",
);

node DumpYard(Prefab) {
    has roof: int = 9,
        tall: int = 20,
        climb_lift: bool = False,
        second: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SlimeCanyon(Prefab) {
    has high_walk: int = 9,
        tall: int = 20,
        river: int = 6,
        low_y: int = 8,
        high_y: int = 8;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PipeGallery(Prefab) {
    has walk: int = 9,
        tall: int = 18,
        pipe_x: int = 12,
        trench: bool = True,
        mezzanine: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SettlingTanks(Prefab) {
    has walk: int = 9,
        tall: int = 19,
        tanks: list[bool] = [],
        booth: int = 0,
        climb: int = 1;

    can choose with Lay entry;

    can rise with Raise entry;
}

node WasteOffice(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 18,
        office: int = 7,
        climb_lift: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PumpAccess(Prefab) {
    has key: str = "",
        deep: int = 12,
        tall: int = 10,
        bottom_steps: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob WASTE1_STRETCHES: list[list[str]] = [
    ["yard", "start"],
    ["canyon", "flow"],
    ["pipes", "flow"],
    ["tanks", "hub"],
    ["pipes", "hub"],
    ["office", "keyroom"],
    ["access", "end"],
    ["access", "gate"],
];
def make_waste1(name: str, key: str) -> Prefab;
