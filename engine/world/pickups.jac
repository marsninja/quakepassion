obj PickupRule {
    has kind: str,
        amount: int,
        capacity: int,
        model: str,
        ammo: str = "",
        ammo_amount: int = 0,
        ammo_capacity: int = 0,
        skin: int = 0,
        bitmask: int = 0,
        armor_mode: str = "replace",
        armor_ratio: float = 0.0,
        powerup: str = "",
        duration: float = 0.0,
        additive: bool = False,
        rot: bool = False,
        max_health_bonus: int = 0,
        capacities: dict[str, int] = {},
        grants: dict[str, int] = {},
        sound: str = "",
        label: str = "",
        extra_model: str = "",
        message: str = "",
        icon: str = "",
        topup: bool = False,
        respawn_sound: str = "",
        classname: str = "",
        mins: Vec3 = Vec3();
}

walker RaiseCapacity {
    has kind: str,
        capacity: int;

    can begin with Inventory entry;
}

edge HasPickup: World --> Pickup {}

node Pickup(Entity) {
    has rule: PickupRule,
        visual: Visual = Visual(),
        active: bool = True,
        waiting_for_use: bool = False,
        activate_on_use: bool = False,
        reusable_use: bool = False,
        activation: Signal = Signal(),
        respawn: float = 0.0,
        remaining: float = 0.0,
        benched: bool = False,
        untouchable: bool = False,
        jitter: float = 0.0,
        seed: int = 1,
        dropped: bool = False,
        released: bool = False,
        lifetime: float = 0.0,
        duration: float = -1.0;
}

node ItemTeam {
    has name: str = "",
        seed: int = 1;
    def pick(members: list[Pickup]) -> Pickup | None;
}

edge TeamMember: ItemTeam --> Pickup {}

edge InTeam: Pickup --> ItemTeam {}

def start_item_team(team: ItemTeam) -> Pickup | None;
def respawn_wait(item: Pickup) -> float;
def item_view(collision: CollisionMap, game: str) -> CollisionMap;
def item_lift(game: str, rule: PickupRule) -> Vec3;

obj Landing {
    has kept: bool = True,
        falls: bool = False;
}

def drop_to_floor(item: Pickup, view: CollisionMap, game: str, suspended: bool) -> Landing;
def remove_pickup(world: World, item: Pickup);
def touch_reach(game: str, rule: PickupRule, body_mins: Vec3, body_maxs: Vec3) -> AABB;
def pickup_contact(start: Vec3, finish: Vec3, reach: AABB) -> bool;

walker PickupTick {
    has player: Player,
        start: Vec3,
        finish: Vec3,
        dt: float,
        game: str = "",
        body_mins: Vec3 = Vec3(x=-16.0, y=-16.0, z=-24.0),
        body_maxs: Vec3 = Vec3(x=16.0, y=16.0, z=32.0),
        top_drop: float = 0.0,
        touching: bool = True,
        advance_time: bool = True,
        kinds: list[str] = [],
        targets: list[Pickup] = [],
        selected_only: bool = False,
        forced: bool = False,
        sounds: list[str] = [],
        messages: list[str] = [],
        picked: list[PickupRule] = [],
        weapons: list[str] = [],
        fresh_weapons: list[str] = [],
        collected: int = 0,
        world: World | None = None;
    def touches(item: Pickup) -> bool;

    can begin with World entry;

    can collect with Pickup entry;
}

def load_pickup_signals(world: World, bsp: Bsp);
