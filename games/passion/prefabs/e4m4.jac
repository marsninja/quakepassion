glob E4M4: str = "q1:e4m4";

glob E4M4_FOES: FoeMix = FoeMix(
    light=["monster_knight", "monster_knight", "monster_wizard"],
    strong=["monster_demon1"],
    heavy_light=["monster_demon1", "monster_hell_knight"],
    heavy_strong=["monster_shambler"],
    heavy_scale=0.4,
);

node HateAntechamber(Prefab) {
    has balcony: int = 6,
        tall: int = 16,
        twin: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node FishGallery(Prefab) {
    has deep: int = 8,
        tall: int = 15,
        walk: int = 7,
        raft: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node HateThrone(Prefab) {
    has dais: int = 5,
        gallery: int = 8,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SinkingAlcoves(Prefab) {
    has gallery: int = 8,
        tall: int = 17,
        pairs: int = 3;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PalaceVault(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        shelf: int = 8,
        tall: int = 16,
        climb: int = 0;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PalaceExit(Prefab) {
    has key: str = "",
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E4M4_STRETCHES: list[list[str]] = [
    ["antechamber", "start"],
    ["fish", "flow"],
    ["throne", "hub"],
    ["throne", "flow"],
    ["alcoves", "flow"],
    ["alcoves", "hub"],
    ["vault", "keyroom"],
    ["exit", "end"],
    ["exit", "gate"],
];
def make_e4m4(name: str, key: str) -> Prefab;
