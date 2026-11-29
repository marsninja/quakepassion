glob COOL1: str = "q2:cool1";

glob COOL1_FOES: FoeMix = FoeMix(
    light=["monster_gunner", "monster_chick", "monster_berserk"],
    strong=["monster_gladiator"],
    heavy_light=["monster_gunner", "monster_gladiator"],
    scale=0.5,
    heavy_scale=0.4,
    flying="monster_hover",
    flying_other="monster_floater",
    flying_odds=0.35,
);

node CoolingIntake(Prefab) {
    has perch: int = 10,
        tall: int = 20,
        stairs: bool = True,
        barge: bool = True,
        foul: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PistonHall(Prefab) {
    has walk: int = 9,
        tall: int = 18,
        pistons: int = 2,
        stairs: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PumpRoom(Prefab) {
    has gallery: int = 9,
        tall: int = 20,
        sump: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CoolingTower(Prefab) {
    has steps: int = 18,
        tall: int = 28,
        upward: bool = True,
        freight: bool = True,
        face: int = 1,
        along: float = 8.0;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ValveTank(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 18,
        tank: int = 8,
        freight: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DrainOutfall(Prefab) {
    has key: str = "",
        tall: int = 16,
        steps_y: int = 4,
        channel: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob COOL1_STRETCHES: list[list[str]] = [
    ["intake", "start"],
    ["pistons", "flow"],
    ["tower", "flow"],
    ["pumps", "hub"],
    ["pistons", "hub"],
    ["tank", "keyroom"],
    ["outfall", "end"],
    ["outfall", "gate"],
];
def make_cool1(name: str, key: str) -> Prefab;
