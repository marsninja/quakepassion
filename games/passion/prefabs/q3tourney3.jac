glob Q3TOURNEY3: str = "q3:q3tourney3",
     Q3TOURNEY3_LIGHT: list[str] = ["monster_hell_knight", "monster_knight"],
     Q3TOURNEY3_HEAVY: list[str] = ["monster_demon1"];

glob HELL_FOES: FoeMix = FoeMix(
    light=Q3TOURNEY3_LIGHT, strong=Q3TOURNEY3_HEAVY, heavy_light=Q3TOURNEY3_HEAVY, scale=0.5
);
def burst(build: Raising, x: float, y: float, z: float, seconds: float);

node HellsPorch(Prefab) {
    has terrace_side: int = 0,
        bridge: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GateBridge(Prefab) {
    has stage: int = 3,
        broken: bool = False,
        outcrop: int = 0,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node AbyssPads(Prefab) {
    has side: int = 0,
        shortcut: bool = False,
        far_z: int = 4,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node GateCourt(Prefab) {
    has stage: int = 4,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node BrimstoneShrine(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 20,
        side: int = 0,
        both: bool = False,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node HellsGate(Prefab) {
    has key: str = "",
        bridge: bool = True,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3TOURNEY3_STRETCHES: list[list[str]] = [
    ["porch", "start"],
    ["bridge", "flow"],
    ["pads", "flow"],
    ["court", "hub"],
    ["court", "flow"],
    ["shrine", "keyroom"],
    ["gate", "end"],
    ["gate", "gate"],
];
def make_q3tourney3(name: str, key: str) -> Prefab;
