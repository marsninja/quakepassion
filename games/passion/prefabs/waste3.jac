glob WASTE3: str = "q2:waste3";

glob WASTE3_FOES: FoeMix = FoeMix(
    light=["monster_soldier", "monster_soldier", "monster_gunner"],
    strong=["monster_berserk"],
    heavy_light=["monster_gunner", "monster_berserk"],
    heavy_strong=["monster_tank"],
    scale=0.6,
    heavy_scale=0.3,
    flying="monster_floater",
);

node SumpGallery(Prefab) {
    has gallery: int = 9,
        tall: int = 18,
        bridge_x: int = 14,
        foul: bool = False,
        climb_lift: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LockChamber(Prefab) {
    has lock_x: int = 12,
        tall: int = 14,
        barge: bool = True,
        low_bridge: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BlowerHall(Prefab) {
    has duct: int = 11,
        tall: int = 20,
        blower: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ReactorCatwalks(Prefab) {
    has upper: int = 9,
        tall: int = 18,
        freights: int = 2;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BlueKeyStore(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 20,
        loft: int = 6,
        stairs: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CoreDoors(Prefab) {
    has key: str = "",
        tall: int = 18,
        doors: int = 2,
        lift_up: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob WASTE3_STRETCHES: list[list[str]] = [
    ["sump", "start"],
    ["lock", "flow"],
    ["blower", "flow"],
    ["catwalks", "hub"],
    ["lock", "hub"],
    ["store", "keyroom"],
    ["core", "end"],
    ["core", "gate"],
];
def make_waste3(name: str, key: str) -> Prefab;
