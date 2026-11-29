glob E2M3: str = "q1:e2m3";

glob E2M3_FOES: FoeMix = FoeMix(
    light=["monster_zombie", "monster_zombie", "monster_ogre"],
    strong=["monster_hell_knight"],
    heavy_light=["monster_ogre", "monster_ogre"],
);
def secret_alcoves(
    build: Raising, cue: Cue, line: int, starts: list[int], z: int, toward: int, kinds: list[str]
);

node CryptGate(Prefab) {
    has tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Cistern(Prefab) {
    has tall: int = 16,
        drawn: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BridgeHall(Prefab) {
    has pit: int = 6,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DecayCrypt(Prefab) {
    has hw: int = 16,
        tall: int = 14,
        shot: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node KnightVault(Prefab) {
    has key: str = "key_gold",
        hall_wide: int = 18,
        deep: int = 6,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CryptExit(Prefab) {
    has key: str = "",
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E2M3_STRETCHES: list[list[str]] = [
    ["gate", "start"],
    ["cistern", "flow"],
    ["bridges", "hub"],
    ["bridges", "flow"],
    ["decay", "flow"],
    ["vault", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_e2m3(name: str, key: str) -> Prefab;
