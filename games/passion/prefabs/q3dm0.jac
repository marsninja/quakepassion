glob Q3DM0: str = "q3:q3dm0",
     Q3DM0_LIGHT: list[str] = ["monster_army", "monster_knight"],
     Q3DM0_HEAVY: list[str] = ["monster_ogre"];

glob Q3DM0_FOES: FoeMix = FoeMix(
    light=Q3DM0_LIGHT, strong=Q3DM0_HEAVY, heavy_light=Q3DM0_HEAVY, scale=0.5
);

node IntroHall(Prefab) {
    has gallery: int = 7,
        access: int = 0,
        round: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node IntroLoop(Prefab) {
    has platform: int = 9,
        access: int = 0,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node IntroPit(Prefab) {
    has ring: int = 4,
        balcony: int = 11,
        sides: list[int] = [],
        teleport: bool = True,
        twin: bool = False,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node IntroSwitchback(Prefab) {
    has deck: int = 9,
        access: int = 0,
        tall: int = 19;

    can choose with Lay entry;

    can rise with Raise entry;
}

node IntroVault(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        gallery: int = 7,
        access: int = 0,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node IntroPortal(Prefab) {
    has key: str = "",
        platform: int = 6,
        access: int = 0,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3DM0_STRETCHES: list[list[str]] = [
    ["hall", "start"],
    ["loop", "flow"],
    ["switchback", "flow"],
    ["pit", "hub"],
    ["vault", "keyroom"],
    ["portal", "end"],
    ["portal", "gate"],
];
def make_q3dm0(name: str, key: str) -> Prefab;
