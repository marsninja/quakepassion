glob STOREY: int = 15;

glob Q3TOURNEY4: str = "q3:q3tourney4",
     Q3TOURNEY4_LIGHT: list[str] = ["monster_wizard", "monster_ogre"],
     Q3TOURNEY4_HEAVY: list[str] = ["monster_shambler"];

glob TOWER_FOES: FoeMix = FoeMix(
    light=Q3TOURNEY4_LIGHT, strong=Q3TOURNEY4_HEAVY, heavy_light=Q3TOURNEY4_HEAVY, scale=0.5
);
def torch(build: Raising, x: float, y: float, z: float, seconds: float);
def door_wall(build: Raising, space: Space, x0: int, wide: int, z: int, y0: int);

node TowerBase(Prefab) {
    has shaft_side: int = 0,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ClimbShaft(Prefab) {
    has side: int = 0,
        tall: int = 34;

    can choose with Lay entry;

    can rise with Raise entry;
}

node StackedHalls(Prefab) {
    has first: int = 0,
        tall: int = 30;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TowerCore(Prefab) {
    has tall: int = 30;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TopVault(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        tall: int = 30;

    can choose with Lay entry;

    can rise with Raise entry;
}

node TowerTop(Prefab) {
    has key: str = "",
        steps: bool = False,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3TOURNEY4_STRETCHES: list[list[str]] = [
    ["base", "start"],
    ["shaft", "flow"],
    ["halls", "flow"],
    ["core", "hub"],
    ["core", "flow"],
    ["vault", "keyroom"],
    ["top", "end"],
    ["top", "gate"],
];
def make_q3tourney4(name: str, key: str) -> Prefab;
