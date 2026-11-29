node Objective {
    has kind: str,
        point: Vec3,
        aim: Vec3 = Vec3(),
        why: str = "",
        signal: Signal | None = None,
        door: Door | None = None,
        train: Train | None = None,
        body: Opponent | None = None,
        item: Pickup | None = None,
        mover: int = 0,
        box: AABB | None = None,
        aim_box: AABB | None = None,
        counter: Signal | None = None;
}

def objective_item_box(item: Pickup) -> AABB;
def objective_volume_center(trigger: TouchTrigger) -> Vec3 | None;
def objective_door_open(door: Door) -> bool;
def objective_mover(world: World, model: int) -> Door | None;
def objective_owner_actions(world: World, source: Signal, why: str) -> list[Objective];

walker FindActions {
    has world: World,
        why: str = "",
        found: list[Objective] = [],
        seen: list[Signal] = [];

    can trace with Signal entry;
}

def objective_key_items(world: World, key: str, why: str) -> list[Objective];
def objective_secret(world: World, model: int) -> Train | None;
def objective_secret_open(train: Train) -> bool;
def secret_objectives(world: World, train: Train, model: int) -> list[Objective];
def train_objectives(world: World, train: Train) -> list[Objective];
def mover_objectives(
    world: World, model: int, player: Player, resting: bool = False
) -> list[Objective];

def:priv mover_objectives_of(
    world: World, leader: Door, model: int, player: Player, resting: bool
) -> list[Objective];
def mover_blocked(world: World, model: int, player: Player) -> bool;
def exit_objectives(world: World, portal: LevelExit) -> list[Objective];
