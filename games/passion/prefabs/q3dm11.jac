glob Q3DM11: str = "q3:q3dm11",
     Q3DM11_LIGHT: list[str] = ["monster_army", "monster_enforcer"],
     Q3DM11_HEAVY: list[str] = ["monster_ogre"];

glob DEVA_FOES: FoeMix = FoeMix(
    light=Q3DM11_LIGHT, strong=Q3DM11_HEAVY, heavy_light=Q3DM11_HEAVY, scale=0.5
);
def deva_traps(build: Raising, fired: Cue, xs: list[int], line: float, z: float, out: int);

node DevaDock(Prefab) {
    has lifted: bool = False,
        grated: bool = True,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DevaGlassDoors(Prefab) {
    has lifted: bool = False,
        hidden: bool = False,
        traps: int = 3,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DevaCatwalks(Prefab) {
    has upper: bool = True,
        crossed: bool = False,
        pools: int = 1,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DevaAtrium(Prefab) {
    has lifted: bool = False,
        bridged: bool = False,
        tall: int = 19;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DevaReactor(Prefab) {
    has lifted: bool = False,
        open_side: bool = False,
        tall: int = 23;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DevaControl(Prefab) {
    has key: str = "key_silver",
        glass: bool = True,
        lifted: bool = False,
        hall_wide: int = 16,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DevaAirlock(Prefab) {
    has key: str = "",
        gantry: bool = True,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3DM11_STRETCHES: list[list[str]] = [
    ["dock", "start"],
    ["glass", "flow"],
    ["catwalks", "flow"],
    ["reactor", "flow"],
    ["atrium", "hub"],
    ["control", "keyroom"],
    ["airlock", "end"],
    ["airlock", "gate"],
];
def make_q3dm11(name: str, key: str) -> Prefab;
