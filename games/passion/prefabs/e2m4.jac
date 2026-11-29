glob E2M4: str = "q1:e2m4";

glob E2M4_FOES: FoeMix = FoeMix(
    light=["monster_zombie", "monster_ogre", "monster_zombie", "monster_knight"],
    strong=["monster_ogre"],
    heavy_light=["monster_ogre", "monster_ogre", "monster_knight"],
    heavy_strong=["monster_demon1", "monster_hell_knight"],
    flying="monster_wizard",
);
def e2m4_bars(
    build: Raising,
    x0: float,
    y0: float,
    x1: float,
    y1: float,
    z: int,
    high: int,
    message: str,
    key: str = "",
) -> Cue;
def e2m4_wall_opens(
    build: Raising, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, direction: int
) -> Cue;
def e2m4_key(build: Raising, key: str, x: float, y: float, z: int) -> Cue;
def e2m4_moat(
    build: Raising, x0: int, x1: int, y0: int, y1: int, depth: int, rim: int = 0, both: bool = False
) -> Space;
def e2m4_stash(build: Raising, x0: int, y0: int, x1: int, y1: int, z: int, face: int, item: str);
def e2m4_closets(
    build: Raising, xs: list[int], side: int, floor: int, opens: Cue, wake: Cue, kinds: list[str]
);

node MoatGate(Prefab) {
    has wall: int = 10,
        tall: int = 24,
        moat_x: int = 14,
        moat_w: int = 5,
        wall_x: int = 26,
        gate_y: int = 16,
        climb: int = 0,
        causeway: bool = False,
        shot: bool = False,
        grotto: bool = True,
        stash: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node CryptUndercroft(Prefab) {
    has gallery: int = 9,
        tall: int = 20,
        ring: bool = True,
        down: int = 0,
        stash: bool = True;

    can choose with Lay entry;
    def opening -> list[int];

    can rise with Raise entry;
}

node TrainChasm(Prefab) {
    has ledge: int = 12,
        near: int = 7,
        far: int = 8,
        upper: bool = False,
        shot: bool = False,
        wet: bool = True,
        nook: bool = True,
        lane: int = 4,
        tall: int = 26;

    can choose with Lay entry;

    can rise with Raise entry;
}

node KeepShaft(Prefab) {
    has first: int = 9,
        second: int = 18,
        stairs: bool = False,
        tall: int = 27;

    can choose with Lay entry;

    can rise with Raise entry;
}

node EbonHall(Prefab) {
    has lower: int = 6,
        upper: int = 15,
        stacked: bool = True,
        lift_low: bool = False,
        refuse: bool = True,
        sunk: bool = False,
        tall: int = 24;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SilverKeep(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        hops: int = 3,
        ledge: int = 8,
        cross: int = 0,
        up: int = 0,
        switch_at: int = 0,
        stash: bool = True,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SwitchVault(Prefab) {
    has key: str = "",
        top: int = 12,
        lifted: bool = True,
        lava: bool = False,
        spots: list[int] = [],
        tall: int = 26;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E2M4_STRETCHES: list[list[str]] = [
    ["moat", "start"],
    ["crypt", "flow"],
    ["chasm", "flow"],
    ["shaft", "flow"],
    ["hall", "hub"],
    ["crypt", "hub"],
    ["hall", "flow"],
    ["keep", "keyroom"],
    ["vault", "end"],
    ["vault", "gate"],
];
def make_e2m4(name: str, key: str) -> Prefab;
