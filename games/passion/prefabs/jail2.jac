glob JAIL2: str = "q2:jail2";

glob JAIL2_FOES: FoeMix = FoeMix(
    light=["monster_infantry", "monster_infantry", "monster_medic"],
    strong=["monster_berserk", "monster_parasite"],
    heavy_light=["monster_gunner", "monster_gladiator"],
    heavy_strong=["monster_tank"],
    heavy_scale=0.5,
);

node Reception(Prefab) {
    has post: int = 3,
        gallery: int = 9,
        climb: bool = True,
        checkpoint: bool = True,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CellTiers(Prefab) {
    has tier: int = 7,
        at_far: bool = True,
        bridge: bool = True,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DrainHall(Prefab) {
    has deep: int = 6,
        gallery: int = 9,
        rising: bool = True,
        grate: bool = True,
        tall: int = 19;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LaserControl(Prefab) {
    has balcony: int = 10,
        fences: int = 1,
        called: bool = False,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SecurityComplex(Prefab) {
    has deck: int = 9,
        in_pit: bool = True,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Observation(Prefab) {
    has key: str = "key_silver",
        upper: int = 7,
        by_lift: bool = True,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Processing(Prefab) {
    has key: str = "",
        balcony: int = 6,
        from_balcony: bool = True,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob JAIL2_STRETCHES: list[list[str]] = [
    ["reception", "start"],
    ["tiers", "flow"],
    ["drain", "hub"],
    ["drain", "flow"],
    ["lasers", "flow"],
    ["complex", "hub"],
    ["complex", "flow"],
    ["observation", "keyroom"],
    ["processing", "end"],
    ["processing", "gate"],
];
def make_jail2(name: str, key: str) -> Prefab;
