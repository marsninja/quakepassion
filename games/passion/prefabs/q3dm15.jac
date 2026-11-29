glob Q3DM15: str = "q3:q3dm15",
     Q3DM15_LIGHT: list[str] = ["monster_knight", "monster_hell_knight"],
     Q3DM15_HEAVY: list[str] = ["monster_demon1"];

glob DEMON_FOES: FoeMix = FoeMix(
    light=Q3DM15_LIGHT, strong=Q3DM15_HEAVY, heavy_light=Q3DM15_HEAVY, scale=0.5
);
def blades(build: Raising, xs: list[int], line: float, z: float, out: int);

node DemonGate(Prefab) {
    has drawbridge: bool = True,
        padded: bool = False,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DemonBladePit(Prefab) {
    has broken: bool = False,
        count: int = 2,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DemonHall(Prefab) {
    has warp: bool = False,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DemonThrone(Prefab) {
    has padded: bool = False,
        pit: bool = True,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DemonAltar(Prefab) {
    has key: str = "key_silver",
        padded: bool = True,
        hall_wide: int = 16,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DemonSanctum(Prefab) {
    has key: str = "",
        padded: bool = False,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3DM15_STRETCHES: list[list[str]] = [
    ["gate", "start"],
    ["blades", "flow"],
    ["hall", "flow"],
    ["throne", "hub"],
    ["altar", "keyroom"],
    ["sanctum", "end"],
    ["sanctum", "gate"],
];
def make_q3dm15(name: str, key: str) -> Prefab;
