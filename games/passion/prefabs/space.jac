glob SPACE: str = "q2:space";

glob SPACE_FOES: FoeMix = FoeMix(
    light=["monster_flyer", "monster_flyer", "monster_hover"],
    strong=["monster_floater"],
    heavy_light=["monster_hover", "monster_floater"],
    scale=0.5,
);

node DockingBay(Prefab) {
    has up: int = 18,
        two_stage: bool = False,
        tall: int = 27;

    can choose with Lay entry;

    can rise with Raise entry;
}

node RingTransporter(Prefab) {
    has top: int = 22,
        corner: bool = False,
        tall: int = 31;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SolarArray(Prefab) {
    has deep: int = 12,
        panel: bool = True,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DishArray(Prefab) {
    has walk: int = 8,
        tall: int = 24;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PowerCore(Prefab) {
    has low_ring: int = 9,
        high_ring: int = 18,
        tall: int = 26;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ControlRoom(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 18,
        by_lift: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ShuttlePort(Prefab) {
    has key: str = "",
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob SPACE_STRETCHES: list[list[str]] = [
    ["dock", "start"],
    ["rings", "flow"],
    ["solar", "flow"],
    ["dish", "flow"],
    ["core", "hub"],
    ["rings", "hub"],
    ["control", "keyroom"],
    ["shuttle", "end"],
    ["shuttle", "gate"],
];
def make_space(name: str, key: str) -> Prefab;
