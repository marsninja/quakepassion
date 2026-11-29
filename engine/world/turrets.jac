import math;

node TurretBase {
    has faces: list[int] = [],
        hulls: list[int] = [],
        origins: list[Vec3] = [],
        pivot: Vec3 = Vec3();
}

node Turret {
    has faces: list[int] = [],
        hulls: list[int] = [],
        origins: list[Vec3] = [],
        pivot: Vec3 = Vec3(),
        pitch: float = 0.0,
        yaw: float = 0.0,
        aim_pitch: float = 0.0,
        aim_yaw: float = 0.0,
        speed: float = 50.0,
        down_limit: float = 30.0,
        up_limit: float = -30.0,
        min_yaw: float = 0.0,
        max_yaw: float = 360.0,
        muzzle: Vec3 = Vec3(),
        driver_spawn: Vec3 | None = None,
        fire: bool = False,
        damage: int = 10,
        crush_wait: float = 0.0;
}

edge Mans: Opponent --> Turret {
    has distance: float = 0.0,
        bearing: float = 0.0,
        height: float = 0.0,
        spotted: bool = False,
        lost_sight: bool = False,
        trail_time: float = 0.0,
        attack_finished: float = 0.0;
}

edge HasTurret: World --> Turret {}

edge Mounts: Turret --> TurretBase {}

def turret_point(fields: dict[str, str]) -> Vec3;

def turret_field(fields: dict[str, str], key: str, fallback: float) -> float;
def normalize_angle(angle: float) -> float;

def wrap_delta(delta: float) -> float;
def snap_eighths(value: float) -> float;
def turret_axes(pitch: float, yaw: float) -> list[Vec3];

def model_parts(bsp: Bsp, collision: CollisionMap, fields: dict[str, str]) -> list[list[int]];
def load_turrets(world: World, bsp: Bsp, collision: CollisionMap);
def link_turret_drivers(world: World) -> list[Opponent];

def pose_turret(breach: Turret, bsp: Bsp, collision: CollisionMap);

walker TurretTick {
    has bsp: Bsp,
        collision: CollisionMap,
        player: Player,
        dt: float,
        clock: float = 0.0,
        world: World | None = None,
        bodies: list[Pushable] = [];

    can begin with World entry;

    can swing with Turret entry;
    def swing_clear(breach: Turret, pitch: float, yaw: float) -> bool;
    def think(driver: Opponent, seat: Mans, breach: Turret);
    def turn(breach: Turret);
    def carry(driver: Opponent, seat: Mans, breach: Turret);
}
