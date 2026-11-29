glob E1M1: str = "q1:e1m1";
def e1m1_foe(dice: Stream, danger: float, heavy: bool = False) -> str;
def e1m1_reward(dice: Stream) -> str;

node Gatehouse(Prefab) {
    has hall_long: int = 9,
        hall_wide: int = 9,
        hall_high: int = 10,
        drop: int = 10,
        well: int = 4,
        well_y: int = 3,
        deck_top: int = 7,
        deck_long: int = 4,
        moat: bool = False,
        moat_x: int = 0,
        moat_long: int = 5,
        stair_low: bool = True,
        button_low: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ComputerHall(Prefab) {
    has deep: int = 5,
        ledge: int = 4,
        balcony: int = 8,
        stairs_x: int = 6,
        walk_x: int = 12,
        tall: int = 20,
        lifted: bool = False,
        hollow: bool = False,
        second_x: int = 0,
        stash_end: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ServiceWays(Prefab) {
    has rise_to: int = 6,
        stones: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node SlimeWalkways(Prefab) {
    has shore: int = 4,
        far_shore: int = 3,
        span: int = 8,
        island_long: int = 3,
        island: int = 6,
        islands: int = 2,
        walk: int = 8,
        headroom: int = 12,
        lanes: list[int] = [],
        island_y: list[int] = [],
        gallery: bool = False,
        climb_y: int = 0;

    can choose with Lay entry;

    can rise with Raise entry;
}

node Slipgate(Prefab) {
    has near: int = 4,
        channel: int = 5,
        dais: int = 7,
        tall: int = 13,
        deadly: bool = True,
        gallery: bool = False,
        gallery_low: bool = True,
        button_low: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node DropShaft(Prefab) {
    has ledge: int = 4,
        top: int = 13,
        tall: int = 24,
        lift_y: int = 3,
        drop_y: int = 8,
        walk_y: int = 6,
        teleport: bool = False,
        hollow: bool = False,
        catwalk: bool = False,
        stash_low: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

node StorageVault(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        shelf: int = 5,
        tall: int = 16,
        stair_up: bool = False;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob E1M1_STRETCHES: list[list[str]] = [
    ["gatehouse", "start"],
    ["ways", "flow"],
    ["hall", "hub"],
    ["walkways", "flow"],
    ["drop", "flow"],
    ["vault", "keyroom"],
    ["slipgate", "end"],
];
def make_e1m1(name: str, key: str) -> Prefab;
