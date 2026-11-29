glob CITY3: str = "q2:city3";

glob CITY3_FOES: FoeMix = FoeMix(
    light=["monster_soldier_ss", "monster_soldier", "monster_chick"],
    strong=["monster_floater"],
    heavy_light=["monster_gunner", "monster_chick"],
    heavy_strong=["monster_tank_commander"],
    scale=0.5,
    heavy_scale=0.3,
);
def stair_in_turn(
    build: Raising,
    cue: Cue,
    x: int,
    y: int,
    z: int,
    direction: int,
    count: int,
    width: int,
    gap: float,
);
def gun_ports(build: Raising, cue: Cue, ports: list[list[float]], direction: int, gap: float);

node UpperGate(Prefab) {
    has gal: int = 7,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PalaceStairs(Prefab) {
    has flight: int = 6,
        tall: int = 26;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GunGallery(Prefab) {
    has bal: int = 7,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Rotunda(Prefab) {
    has gal: int = 7,
        upper: int = 14,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SecurityHall(Prefab) {
    has gal: int = 7,
        sunk: int = 6,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node RoyalChamber(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        dais: int = 5,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SummitBalcony(Prefab) {
    has key: str = "",
        bal: int = 10,
        tall: int = 24;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob CITY3_STRETCHES: list[list[str]] = [
    ["gate", "start"],
    ["stairs", "flow"],
    ["guns", "flow"],
    ["security", "flow"],
    ["rotunda", "hub"],
    ["royal", "keyroom"],
    ["summit", "end"],
    ["summit", "gate"],
];
def make_city3(name: str, key: str) -> Prefab;
