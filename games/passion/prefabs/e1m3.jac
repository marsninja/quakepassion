glob E1M3: str = "q1:e1m3";

glob E1M3_FOES: FoeMix = FoeMix(
    light=["monster_zombie", "monster_zombie", "monster_wizard"],
    strong=["monster_ogre"],
    heavy_light=["monster_zombie", "monster_zombie", "monster_ogre"],
    heavy_strong=["monster_demon1"],
);
def e1m3_reward(dice: Stream) -> str;

node CryptStair(Prefab) {
    has landing: int = 7,
        drop: int = 9,
        crypt: int = 16,
        tall: int = 15,
        twin: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Catacombs(Prefab) {
    has block: int = 5,
        tall: int = 9,
        flooded: bool = False,
        raft: bool = False,
        barred: bool = False,
        hidden: bool = False,
        diagonal: bool = False;

    can choose with Lay entry;
    def wet_block(i: int, j: int) -> bool;

    can rise with Raise entry;
}

node Graveyard(Prefab) {
    has channel_x: int = 10,
        channel: int = 6,
        lane: int = 6,
        terrace: int = 5,
        tall: int = 16,
        top: int = 6,
        tomb: bool = False,
        stones: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SunkenCrypt(Prefab) {
    has ledge: int = 8,
        tall: int = 18,
        turning: bool = False,
        gallery: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PitFerry(Prefab) {
    has near: int = 6,
        span: int = 12,
        far: int = 7,
        tall: int = 15,
        deep: int = 8,
        far_top: int = 0,
        lava: bool = False,
        wet: bool = False,
        two: bool = False,
        plat: bool = False,
        called: bool = False,
        up_y: int = 1;

    can choose with Lay entry;

    can rise with Raise entry;
}

def ring_top(
    x0: int, y0: int, x1: int, y1: int, width: int, steps: int, start: int, face: int
) -> float;

node BoneWell(Prefab) {
    has climb: int = 16,
        start_at: int = 0,
        top_along: float = 0.0,
        down: bool = True,
        plat: bool = False,
        elevator: bool = False,
        barred: bool = False,
        tall: int = 26;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GoldCrypt(Prefab) {
    has key: str = "key_gold",
        hall_wide: int = 14,
        tall: int = 10,
        depth: int = 16,
        winding: bool = False,
        start_at: int = 0,
        hidden: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Nave(Prefab) {
    has key: str = "",
        gate_x: int = 20,
        tall: int = 20,
        perch: int = 0,
        elevator: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E1M3_STRETCHES: list[list[str]] = [
    ["crypt_stair", "start"],
    ["catacombs", "flow"],
    ["catacombs", "hub"],
    ["graveyard", "flow"],
    ["sunken", "flow"],
    ["ferry", "flow"],
    ["well", "flow"],
    ["gold_crypt", "keyroom"],
    ["nave", "end"],
    ["nave", "gate"],
];
def make_e1m3(name: str, key: str) -> Prefab;
