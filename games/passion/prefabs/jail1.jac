glob JAIL1: str = "q2:jail1";

glob JAIL1_FOES: FoeMix = FoeMix(
    light=["monster_infantry", "monster_infantry", "monster_gunner"],
    strong=["monster_berserk"],
    heavy_light=["monster_gunner", "monster_berserk"],
    heavy_strong=["monster_gladiator"],
    heavy_scale=0.6,
    flying="monster_flyer",
);

node PrisonApproach(Prefab) {
    has plateau: int = 5,
        blocks: int = 6,
        rows: int = 5,
        wall: int = 11,
        drawbridge: bool = False,
        heights: list[list[int]] = [],
        tall: int = 26;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SecurityGrid(Prefab) {
    has booth: int = 12,
        gates: int = 2,
        shot: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Gatehouse(Prefab) {
    has balcony: int = 6,
        north: bool = True,
        by_lift: bool = False,
        second: bool = False,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GuardTowerYard(Prefab) {
    has tower: int = 9,
        by_lift: bool = False,
        drawn_bridge: bool = False,
        winch: bool = True,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node MoatTunnels(Prefab) {
    has post: int = 12,
        by_lift: bool = False,
        grate: bool = True,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node WardenOffice(Prefab) {
    has key: str = "key_silver",
        office: int = 7,
        deep: int = 10,
        by_lift: bool = False,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CellBlock(Prefab) {
    has key: str = "",
        gallery: int = 9,
        out_high: bool = False,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob JAIL1_STRETCHES: list[list[str]] = [
    ["approach", "start"],
    ["grid", "flow"],
    ["gatehouse", "flow"],
    ["tower", "hub"],
    ["tower", "flow"],
    ["tunnels", "flow"],
    ["tunnels", "hub"],
    ["warden", "keyroom"],
    ["cells", "end"],
    ["cells", "gate"],
];
def make_jail1(name: str, key: str) -> Prefab;
