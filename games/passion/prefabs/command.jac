glob COMMAND: str = "q2:command";

glob COMMAND_FOES: FoeMix = FoeMix(
    light=["monster_gunner", "monster_soldier_light", "monster_chick"],
    strong=["monster_floater"],
    heavy_light=["monster_gunner", "monster_gladiator"],
    heavy_strong=["monster_tank"],
    scale=0.6,
    heavy_scale=0.3,
);

node CommandEntry(Prefab) {
    has up: int = 9,
        deck_x: int = 14,
        by_lift: bool = True,
        tall: int = 19;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CoolantChamber(Prefab) {
    has gal: int = 6,
        deep: int = 6,
        sunk_valve: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TankHall(Prefab) {
    has mez: int = 9,
        stairs: bool = False,
        nest_x: int = 14,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PumpStation(Prefab) {
    has up: int = 9,
        part_x: int = 18,
        tall: int = 19;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CPUCore(Prefab) {
    has gal: int = 9,
        slime: bool = False,
        bridges: int = 2,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CommsRoom(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 18,
        gal: int = 7,
        by_lift: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LaunchAccess(Prefab) {
    has key: str = "",
        top: int = 12,
        by_lift: bool = True,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob COMMAND_STRETCHES: list[list[str]] = [
    ["entry", "start"],
    ["chamber", "flow"],
    ["pumps", "flow"],
    ["core", "flow"],
    ["tanks", "hub"],
    ["pumps", "hub"],
    ["comms", "keyroom"],
    ["launch", "end"],
    ["launch", "gate"],
];
def make_command(name: str, key: str) -> Prefab;
