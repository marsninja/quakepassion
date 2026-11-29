import math;

edge HasTraversal: World --> Traversal {}

edge ArrivesAt: Traversal --> Destination {}

edge FollowsTrain: Traversal --> TeleportTrain {}

node Destination {
    has origin: Vec3,
        yaw: float = 0.0,
        pitch: float = 0.0,
        exit_speed: float = 300.0,
        hold_time: float = 0.0,
        speaker: Speaker | None = None;
}

node Traversal {
    has volume: CollisionMap,
        kind: str,
        velocity: Vec3 = Vec3(),
        once: bool = False,
        enabled: bool = True,
        activations: int = 0,
        nav_entry: Vec3 | None = None,
        nav_exit: Vec3 | None = None,
        activation: Signal = Signal(),
        gated: bool = False,
        window: float = 0.0,
        game: str = "",
        monsters: bool = False,
        in_contact: bool = False,
        sound_wait: float = 0.0;
}

def touches_volume(
    volume: CollisionMap, origin: Vec3, width: float = 16.0, top: float = 32.0
) -> bool;
def sweeps_volume(
    volume: CollisionMap, start: Vec3, finish: Vec3, width: float = 16.0, top: float = 32.0
) -> bool;

glob MONSTER_SWEEP_LIMIT: float = 256.0;
def monster_touches(volume: CollisionMap, actor: Opponent) -> bool;
def teleport_flash(world: World, origin: Vec3);

walker TraversalTick {
    has player: Player,
        collision: CollisionMap,
        start: Vec3,
        dt: float,
        touching: bool = True,
        relocated: bool = False,
        targets: list[Traversal] = [],
        selected_only: bool = False,
        bystander: Player | None = None,
        bystander_height: float = 22.0,
        tally: CombatState | None = None,
        world: World | None = None,
        cues: list[str] = [];
    can begin with World entry;

    can touch with Traversal entry;
}

walker TeleportMonsters {
    has collision: CollisionMap,
        dt: float,
        player: Player | None = None,
        player_height: float = 22.0,
        tally: CombatState | None = None,
        movers: list[Opponent] = [],
        grenades: list[Projectile] = [],
        world: World | None = None,
        arrivals: int = 0,
        launches: int = 0;

    can begin with World entry;
    can settle with World exit;

    can touch with Traversal entry;

    def arrive(actor: Opponent, destination: Destination);
}

def entity_origin(entity: MapEntity) -> Vec3;
def load_traversal(world: World, bsp: Bsp) -> CollisionMap;
