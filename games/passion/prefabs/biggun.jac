glob BIGGUN: str = "q2:biggun";

glob BIGGUN_FOES: FoeMix = FoeMix(
    light=["monster_soldier_ss", "monster_soldier_ss", "monster_gunner"],
    strong=["monster_gunner"],
    heavy_light=["monster_gunner", "monster_soldier_ss"],
    heavy_strong=["monster_gladiator"],
    scale=0.6,
    heavy_scale=0.4,
    flying="monster_flyer",
);

node GunYard(Prefab) {
    has barrel: int = 16,
        tall: int = 26,
        porch: int = 5,
        fence_x: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node LaserGuard(Prefab) {
    has gallery: int = 9,
        tall: int = 17,
        fences: int = 3,
        shot: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ShellHoist(Prefab) {
    has top: int = 22,
        hoist: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GunStores(Prefab) {
    has flight: int = 4,
        run: int = 11;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GunTurret(Prefab) {
    has gallery: int = 9,
        tall: int = 26,
        hoist: bool = False,
        flights: int = 1;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GunBay(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 18,
        pad: int = 4,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GunBreech(Prefab) {
    has key: str = "",
        tall: int = 20,
        shot: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob BIGGUN_STRETCHES: list[list[str]] = [
    ["yard", "start"],
    ["lasers", "flow"],
    ["hoist", "flow"],
    ["stores", "flow"],
    ["turret", "hub"],
    ["bay", "keyroom"],
    ["breech", "end"],
    ["breech", "gate"],
];
def make_biggun(name: str, key: str) -> Prefab;
