glob MINTRO: str = "q2:mintro";
def mintro_foe(dice: Stream, danger: float, heavy: bool = False, flying: bool = False) -> str;

node CliffRoad(Prefab) {
    has road: int = 7,
        shelf: int = 4,
        deep: int = 8,
        up: int = 7,
        arch_x: int = 6,
        by_lift: bool = False,
        stream: bool = True,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PipeYard(Prefab) {
    has dock: int = 6,
        up: int = 9,
        walk: int = 4,
        house_x: int = 8,
        stair_west: bool = False,
        vent: bool = True,
        tall: int = 19;

    can choose with Lay entry;

    can rise with Raise entry;
}

node QuarryPit(Prefab) {
    has deep: int = 10,
        tall: int = 12,
        spiral_start: int = 0,
        by_lift: bool = False,
        pond: bool = True,
        bridge_y: int = 12;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SlideBridge(Prefab) {
    has near: int = 7,
        spans: int = 4,
        far: int = 3,
        deep: int = 9,
        gallery: int = 6,
        lava: bool = True,
        low_switch: bool = True,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

node HoverCavern(Prefab) {
    has drop: int = 15,
        mid: int = 8,
        top: int = 9,
        bridge: bool = True,
        lake: bool = True;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ForemanShack(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        ledge: int = 6,
        way_up: int = 0,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node MineElevator(Prefab) {
    has key: str = "",
        shaft: int = 10,
        by_lift: bool = True,
        tall: int = 14;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob MINTRO_STRETCHES: list[list[str]] = [
    ["road", "start"],
    ["yard", "flow"],
    ["bridge", "flow"],
    ["cavern", "flow"],
    ["quarry", "hub"],
    ["yard", "hub"],
    ["cavern", "hub"],
    ["shack", "keyroom"],
    ["lift", "end"],
    ["lift", "gate"],
];
def make_mintro(name: str, key: str) -> Prefab;
