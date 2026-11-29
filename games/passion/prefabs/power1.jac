glob POWER1: str = "q2:power1";

glob POWER1_FOES: FoeMix = FoeMix(
    light=["monster_berserk", "monster_chick", "monster_soldier"],
    strong=["monster_chick"],
    heavy_light=["monster_berserk", "monster_chick"],
    heavy_strong=["monster_gladiator"],
    scale=0.7,
    heavy_scale=0.5,
    flying="monster_flyer",
    flying_other="monster_hover",
    flying_odds=0.4,
);

node PlantGate(Prefab) {
    has porch: int = 3,
        gantry: int = 10,
        tall: int = 24,
        climb_lift: bool = False,
        porch_side: bool = False,
        crossing: bool = True,
        cross_x: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TurbineHall(Prefab) {
    has walk: int = 7,
        tall: int = 17,
        both: bool = True,
        climb_lift: bool = False,
        trench: bool = False,
        turbines: list[int] = [],
        crossings: list[int] = [];

    can choose with Lay entry;

    can rise with Raise entry;
}

node FanShaft(Prefab) {
    has top: int = 12,
        tall: int = 21,
        upward: bool = True,
        climb: int = 0;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ReactorHall(Prefab) {
    has gallery: int = 9,
        deep: int = 7,
        tall: int = 20,
        bridges: int = 1,
        pit_stair: bool = True,
        updraft: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node KeyVault(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 18,
        deep: int = 12,
        stairs: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Switchyard(Prefab) {
    has key: str = "",
        tower: bool = True,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob POWER1_STRETCHES: list[list[str]] = [
    ["gate", "start"],
    ["turbines", "flow"],
    ["turbines", "hub"],
    ["shaft", "flow"],
    ["reactor", "hub"],
    ["reactor", "flow"],
    ["vault", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_power1(name: str, key: str) -> Prefab;
