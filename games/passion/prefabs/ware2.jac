glob WARE2: str = "q2:ware2";

glob WARE2_FOES: FoeMix = FoeMix(
    light=["monster_infantry", "monster_infantry", "monster_parasite"],
    strong=["monster_berserk", "monster_soldier_ss"],
    heavy_light=["monster_gunner", "monster_berserk"],
    heavy_strong=["monster_tank"],
    heavy_scale=0.5,
);
def blast_crate(build: Raising, x: int, y: int, z: int);

node TruckBay(Prefab) {
    has dock: int = 4,
        trucks: int = 2,
        by_lift: bool = False,
        hidden: bool = True,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node OfficeRow(Prefab) {
    has upper: int = 11,
        storeys: int = 2,
        from_office: bool = False,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CrateIncline(Prefab) {
    has deck: int = 9,
        deck_x: int = 16,
        by_lift: bool = False,
        powered: bool = True,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node StorageRacks(Prefab) {
    has rack: int = 6,
        rising: bool = True,
        far_stair: bool = True,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node FreightDrop(Prefab) {
    has drop: int = 13,
        room_x: int = 14,
        by_stair: bool = True,
        tall: int = 10;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ForemanOffice(Prefab) {
    has key: str = "key_silver",
        office: int = 9,
        by_lift: bool = False,
        glass: bool = True,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node FreightBay(Prefab) {
    has key: str = "",
        deck: int = 5,
        by_lift: bool = True,
        tall: int = 46;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob WARE2_STRETCHES: list[list[str]] = [
    ["trucks", "start"],
    ["offices", "flow"],
    ["incline", "flow"],
    ["incline", "hub"],
    ["racks", "hub"],
    ["racks", "flow"],
    ["drop", "flow"],
    ["foreman", "keyroom"],
    ["freight", "end"],
    ["freight", "gate"],
];
def make_ware2(name: str, key: str) -> Prefab;
