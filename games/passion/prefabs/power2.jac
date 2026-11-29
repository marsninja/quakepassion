glob POWER2: str = "q2:power2";

glob POWER2_FOES: FoeMix = FoeMix(
    light=["monster_gunner", "monster_berserk", "monster_chick"],
    strong=["monster_gladiator"],
    heavy_light=["monster_gladiator", "monster_berserk"],
    scale=0.5,
    heavy_scale=0.4,
    flying="monster_flyer",
);

node ReactorLobby(Prefab) {
    has balcony: int = 8,
        tall: int = 18,
        twin: bool = False,
        pit: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CoolantChannel(Prefab) {
    has gantry: int = 9,
        tall: int = 18,
        deep: int = 6,
        slime: bool = False,
        bridge_x: int = 16,
        drawn_x: int = 0;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CoreChamber(Prefab) {
    has gallery: int = 9,
        tall: int = 20,
        wrap: bool = False,
        bridges: list[int] = [];

    can choose with Lay entry;

    can rise with Raise entry;
}

node VentShaft(Prefab) {
    has first: int = 9,
        second: int = 18,
        tall: int = 26,
        flip: bool = False,
        pads: bool = True,
        freight: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DataVault(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        mezzanine: int = 7,
        tall: int = 15,
        stairs: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node MeltdownRun(Prefab) {
    has key: str = "",
        tall: int = 14,
        deep: int = 9,
        bend: bool = False,
        raised: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob POWER2_STRETCHES: list[list[str]] = [
    ["lobby", "start"],
    ["channel", "flow"],
    ["vents", "flow"],
    ["core", "hub"],
    ["vault", "keyroom"],
    ["meltdown", "end"],
    ["meltdown", "gate"],
];
def make_power2(name: str, key: str) -> Prefab;
