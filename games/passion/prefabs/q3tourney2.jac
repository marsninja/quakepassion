glob Q3TOURNEY2: str = "q3:q3tourney2",
     Q3TOURNEY2_LIGHT: list[str] = ["monster_knight", "monster_ogre"],
     Q3TOURNEY2_HEAVY: list[str] = ["monster_hell_knight"];

glob PROVING_FOES: FoeMix = FoeMix(
    light=Q3TOURNEY2_LIGHT, strong=Q3TOURNEY2_HEAVY, heavy_light=Q3TOURNEY2_HEAVY, scale=0.5
);
def flare(build: Raising, x: float, y: float, z: float, seconds: float);

node ProvingGate(Prefab) {
    has gallery: int = 10,
        side: int = 0,
        sunk: bool = False,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ProvingRing(Prefab) {
    has deep: int = 6,
        balcony: int = 10,
        two_pads: bool = False,
        tele: bool = False,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SwitchbackHall(Prefab) {
    has side: int = 0,
        tele: bool = False,
        tall: int = 25;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ProvingCourt(Prefab) {
    has gallery: int = 10,
        balcony: int = 18,
        tall: int = 27;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TrialShrine(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 18,
        tele: bool = False,
        two_pads: bool = False,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ProvingEnd(Prefab) {
    has key: str = "",
        dais: int = 8,
        steps: bool = False,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3TOURNEY2_STRETCHES: list[list[str]] = [
    ["gate", "start"],
    ["ring", "flow"],
    ["switchback", "flow"],
    ["court", "hub"],
    ["court", "flow"],
    ["shrine", "keyroom"],
    ["end", "end"],
    ["end", "gate"],
];
def make_q3tourney2(name: str, key: str) -> Prefab;
