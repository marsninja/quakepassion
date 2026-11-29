import math;

node ItemDrop {
    has kind: str = "",
        rule: PickupRule = PickupRule(kind="", amount=0, capacity=0, model=""),
        spin: float = 0.0,
        bob: float = 0.0;
}

edge HasItemDrop: World --> ItemDrop {}

edge DropsAs: ItemDrop --> ModelResource {}

glob DROP_LIFETIME: float = 30.0;

glob DROPPED_POWERUPS: list[str] = [
    "quad",
    "battlesuit",
    "haste",
    "invisibility",
    "regen",
    "flight",
];

glob ITEM_RADIUS: float = 15.0;

node Flight {
    has velocity: Vec3 = Vec3(),
        rest_lift: float = 1.0;
}

edge HasFlight: World --> Flight {}

edge Carries: Flight --> Pickup {}

def toss_crandom(world: World) -> float;
def drop_kind(rule: PickupRule) -> str;
def place_drop(world: World, drop: ItemDrop, origin: Vec3, yaw: float, area: Area | None) -> Pickup
    | None;
def drop_item(
    world: World,
    actor: Player,
    drop: ItemDrop,
    yaw: float,
    collision: CollisionMap,
    area: Area,
    eye_height: float,
) -> Pickup | None;
def dropped_items(world: World) -> list[Pickup];
def flight_of(item: Pickup) -> Flight | None;
def restore_drop(
    world: World,
    kind: str,
    origin: Vec3,
    yaw: float,
    area: Area | None,
    lifetime: float,
    duration: float,
    velocity: Vec3 | None = None,
) -> Pickup | None;

walker TossTick {
    has collision: CollisionMap,
        dt: float,
        game: str = "",
        world: World | None = None,
        clipped: CollisionMap | None = None;

    def sweep(start: Vec3, finish: Vec3) -> Trace;

    can begin with World entry;

    can fly with Flight entry;
    def settle(world: World, flight: Flight);
}

def end_flight(world: World, flight: Flight);
def let_fall(world: World, item: Pickup, velocity: Vec3 | None = None);
def in_flight(item: Pickup) -> bool;
def toss_items(
    world: World, actor: Player, weapon: str, collision: CollisionMap, eye_height: float
) -> list[Pickup];
