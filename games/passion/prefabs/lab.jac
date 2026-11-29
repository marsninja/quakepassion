glob LAB: str = "q2:lab";

glob LAB_FOES: FoeMix = FoeMix(
    light=["monster_parasite", "monster_parasite", "monster_chick"],
    strong=["monster_brain"],
    heavy_light=["monster_chick", "monster_brain"],
    heavy_strong=["monster_medic"],
    scale=0.5,
    heavy_scale=0.4,
);
def tanks_along(
    build: Raising, side: int, xs: list[int], floor: int, deep: int, high: int
) -> list[list[list[float]]];

node Decontamination(Prefab) {
    has lock_x: int = 16,
        deck_z: int = 7,
        side: int = 14,
        sunken: bool = False,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SpecimenRow(Prefab) {
    has gal: int = 7,
        side: int = 14,
        far_stair: bool = False,
        ledge: bool = False,
        walk_x: int = 14,
        from_far: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ForcefieldHall(Prefab) {
    has divide: int = 18,
        deck_z: int = 8,
        pit: bool = True,
        by_lift: bool = True,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node MaintenanceBridge(Prefab) {
    has near: int = 7,
        span: int = 7,
        depth: int = 9,
        booth: bool = True,
        slime: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LabStack(Prefab) {
    has mid: int = 9,
        top: int = 18,
        atrium: bool = False,
        tall: int = 27;

    can choose with Lay entry;

    can rise with Raise entry;
}

node OperatingTheatre(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        gal: int = 6,
        by_lift: bool = False,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LabExit(Prefab) {
    has key: str = "",
        well: bool = False,
        drop: int = 8,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob LAB_STRETCHES: list[list[str]] = [
    ["decon", "start"],
    ["specimens", "flow"],
    ["bridge", "flow"],
    ["stack", "flow"],
    ["stack", "hub"],
    ["forcefield", "hub"],
    ["theatre", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_lab(name: str, key: str) -> Prefab;
