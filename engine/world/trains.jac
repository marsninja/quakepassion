node TrackPoint {
    has entity: int,
        name: str,
        origin: Vec3,
        hold_time: float = 0.0,
        speed: float = 0.0,
        teleport: bool = False,
        stop: bool = False,
        combat: bool = False,
        activation: Signal = Signal();
}

edge TrackNext: TrackPoint --> TrackPoint {}

edge HasElevator: World --> Elevator {}

edge Lifts: Elevator --> Train {}

node Elevator {
    has activation: Signal = Signal();
}

edge HasTrack: World --> TrackPoint {}

edge HasTrain: World --> Train {}

walker TrainRoute {
    has points: list[TrackPoint] = [],
        seen: list[int] = [];

    can follow with TrackPoint entry;
}

node Train {
    has model: int,
        game: str,
        anchor: Vec3,
        current: TrackPoint,
        kind: str = "train",
        shootable: bool = False,
        destination: TrackPoint | None = None,
        motion: Vec3 = Vec3(),
        speed: float = 100.0,
        running: bool = True,
        toggle: bool = False,
        started: bool = False,
        remaining: float = 0.1,
        damage: int = 2,
        damage_wait: float = 0.0,
        activation: Signal = Signal(),
        faces: list[int] = [],
        hulls: list[int] = [],
        origins: list[Vec3] = [],
        extents: list[AABB] = [],
        bounds: AABB = AABB(mins=Vec3(), maxs=Vec3()),
        touch_message: str = "",
        message_wait: float = 0.0,
        start_voice: Speaker | None = None,
        move_voice: Speaker | None = None,
        stop_voice: Speaker | None = None,
        was_moving: bool = False;
}

def voice_train(world: World, train: Train, voices: list[str]);

def train_position(train: Train, motion: Vec3, bsp: Bsp, collision: CollisionMap);

def load_trains(world: World, bsp: Bsp, collision: CollisionMap);
def load_elevators(world: World, bsp: Bsp);

def attach_train(world: World, bsp: Bsp, collision: CollisionMap, train: Train);
def move_train(
    train: Train,
    motion: Vec3,
    bsp: Bsp,
    collision: CollisionMap,
    bodies: list[Pushable],
    world: World | None = None,
) -> bool;

walker TrainTick {
    has bsp: Bsp,
        collision: CollisionMap,
        dt: float,
        player: Player | None = None,
        tracks: list[TrackPoint] = [],
        message: str = "",
        cues: list[str] = [],
        world: World | None = None,
        bodies: list[Pushable] = [],
        gathered: bool = False;
    def pushables -> list[Pushable];
    def voice(train: Train);
    def touch_note(train: Train);

    can begin with World entry;
    can call with Elevator entry;

    can advance with Train entry;
}

walker ShootMover {
    has model: int,
        amount: int = 1;

    can begin with World entry;

    can door with Door entry;

    can hit with Train entry;
}

walker BlastMover {
    has origin: Vec3,
        amount: int,
        radius: float,
        game: str,
        collision: CollisionMap,
        player: Player,
        energy_burst: bool = False;

    can begin with World entry;
    can train with Train entry;

    can hit with Door entry;
}

def secret_open_motion(train: Train) -> Vec3;
