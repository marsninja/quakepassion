glob E1M5: str = "q1:e1m5";

glob E1M5_FOES: FoeMix = FoeMix(
    light=["monster_knight", "monster_knight", "monster_army"],
    strong=["monster_ogre"],
    heavy_light=["monster_knight", "monster_knight", "monster_ogre"],
    heavy_strong=["monster_demon1"],
);
def e1m5_worst(dice: Stream, danger: float) -> str;
def crenels(build: Raising, line: int, start: int, finish: int, z: int, along_x: bool);

node KeepCourtyard(Prefab) {
    has walk: int = 9,
        deep: int = 4,
        tall: int = 20,
        lifted: bool = False,
        well: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Battlements(Prefab) {
    has walk: int = 9,
        deep: int = 5,
        tall: int = 20,
        lifted: bool = False,
        bridge: bool = False,
        low_spikes: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ThroneKeep(Prefab) {
    has dais: int = 7,
        rise_to: int = 9,
        hw: int = 18,
        tall: int = 24;

    can choose with Lay entry;

    can rise with Raise entry;
}

node KeyTower(Prefab) {
    has key: str = "key_gold",
        hall_wide: int = 16,
        top: int = 20,
        tall: int = 28,
        landing: int = 10;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SpikeBridge(Prefab) {
    has quay: int = 6,
        canal: int = 9,
        far_quay: int = 7,
        cross_x: int = 12,
        tall: int = 18,
        ridden: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node FloodedCrypt(Prefab) {
    has near: int = 6,
        span: int = 13,
        far_side: int = 9,
        tall: int = 21,
        catwalk: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ShamblerVault(Prefab) {
    has hw: int = 14,
        tall: int = 18,
        plinth: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PortcullisGate(Prefab) {
    has key: str = "",
        gate_x: int = 14,
        tall: int = 18,
        shot: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E1M5_STRETCHES: list[list[str]] = [
    ["courtyard", "start"],
    ["battlements", "flow"],
    ["throne", "hub"],
    ["throne", "flow"],
    ["tower", "keyroom"],
    ["spikes", "flow"],
    ["crypt", "flow"],
    ["vault", "flow"],
    ["portcullis", "end"],
    ["portcullis", "gate"],
];
def make_e1m5(name: str, key: str) -> Prefab;
