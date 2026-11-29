import math;

edge HasRotator: World --> Rotator {}

node Rotator {
    has model: int,
        kind: str = "spin",
        faces: list[int] = [],
        hulls: list[int] = [],
        origins: list[Vec3] = [],
        pivot: Vec3 = Vec3(),
        axis: Vec3 = Vec3(y=1.0),
        speed: float = 100.0,
        height: float = 0.0,
        period: float = 1.0,
        phase: float = 0.0,
        active: bool = True,
        toggle: bool = False,
        damage: int = 2,
        touch_pain: bool = False,
        clock: float = 0.0,
        crush_wait: float = 0.0,
        activation: Signal = Signal();
    def pose(t: float) -> list[Vec3];
}

def turn_for(angles: Vec3) -> Basis | None;

def place(mover: Rotator, t: float, bsp: Bsp, collision: CollisionMap);

def touching(
    mover: Rotator, collision: CollisionMap, origin: Vec3, t: float, top_drop: float
) -> bool;
def yaw_step(a: Vec3, b: Vec3) -> float;

walker RotatorTick {
    has bsp: Bsp,
        collision: CollisionMap,
        dt: float,
        player: Player | None = None,
        world: World | None = None,
        bodies: list[Pushable] = [];

    can start with World entry;

    can advance with Rotator entry;

    def crush(mover: Rotator, victim: Player);

    def hurt(victim: Player, amount: int);
}

def load_rotators(world: World, bsp: Bsp, collision: CollisionMap);
