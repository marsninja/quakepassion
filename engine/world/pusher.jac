import math;

obj HullStep {
    has index: int,
        offset_from: Vec3,
        offset_to: Vec3,
        turn_from: Basis | None = None,
        turn_to: Basis | None = None,
        yaw: float = 0.0,
        bounds: AABB | None = None;
    def near(view: CollisionMap, origin: Vec3, margin: float) -> bool;
    def carry(point: Vec3) -> Vec3;
}

obj Pushable {
    has entity: Entity,
        view: CollisionMap,
        lift: Vec3 = Vec3(),
        client: bool = False,
        margin: float = 1.0;
    def origin -> Vec3;
    def settled -> bool;
    def present -> bool;
    def blocks(game: str) -> bool;
}

def hull_contact(view: CollisionMap, index: int, start: Vec3, finish: Vec3) -> Trace;
def reach_margin(view: CollisionMap) -> float;
def stands_on(body: Pushable, step: HullStep) -> bool;
def caught_by(body: Pushable, step: HullStep) -> bool;
def clear_at(body: Pushable, origin: Vec3) -> bool;
def held_by(body: Pushable, steps: list[HullStep]) -> HullStep | None;
def riders_of(hulls: list[int], bodies: list[Pushable]) -> list[Pushable];
def place_steps(collision: CollisionMap, steps: list[HullStep], forward: bool);
def steps_extent(collision: CollisionMap, steps: list[HullStep]) -> AABB;
def push_move(
    collision: CollisionMap, steps: list[HullStep], bodies: list[Pushable], game: str
) -> Pushable | None;

def held_step(body: Pushable, bodies: list[Pushable], holds: list[HullStep | None]) -> HullStep
    | None;
def clear_item(world: World, item: Pickup, game: str);

node PushRoster {
    has serial: int = -1,
        monsters: int = -1,
        items: int = -1,
        game: str = "",
        bodies: list[Pushable] = [];
}

edge HasPushRoster: World --> PushRoster {}

walker GatherPushables {
    has collision: CollisionMap,
        game: str = "",
        player: Player | None = None,
        bodies: list[Pushable] = [],
        views: dict[str, CollisionMap] = {},
        roster: PushRoster | None = None;

    can begin with World entry;

    can monster with Opponent entry;

    can item with Pickup entry;

    def enlist(body: Pushable);
}
