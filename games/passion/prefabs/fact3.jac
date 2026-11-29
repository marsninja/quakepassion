glob FACT3: str = "q2:fact3";

glob FACT3_FOES: FoeMix = FoeMix(
    light=["monster_soldier_light", "monster_soldier"],
    strong=["monster_gunner"],
    heavy_light=["monster_gunner", "monster_soldier_ss"],
    heavy_strong=["monster_gladiator"],
    scale=0.5,
);

node UpperLobby(Prefab) {
    has deck: int = 6,
        by_lift: bool = False,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SinkingFloor(Prefab) {
    has drop: int = 11,
        tall: int = 10;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SlimeDuct(Prefab) {
    has tall: int = 11;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ProductionLine(Prefab) {
    has gantry: int = 5,
        way_up: int = 0,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DesignOffice(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 18,
        office: int = 4,
        rising: bool = False,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node WorksExit(Prefab) {
    has key: str = "",
        by_walk: bool = True,
        tall: int = 13;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob FACT3_STRETCHES: list[list[str]] = [
    ["lobby", "start"],
    ["sinking", "flow"],
    ["duct", "flow"],
    ["line", "hub"],
    ["line", "flow"],
    ["office", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_fact3(name: str, key: str) -> Prefab;
