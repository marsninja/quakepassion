import math;

edge HasShooter: World --> Shooter {}

node Shooter {
    has origin: Vec3,
        direction: Vec3 = Vec3(x=1.0),
        kind: str = "spike",
        interval: float = 0.0,
        clock: float = 0.0,
        speed: float = 1000.0,
        spread: float = 0.0,
        damage: int = 15,
        random_state: int = 1,
        speaker: Speaker | None = None,
        activation: Signal = Signal();

    def random -> float;
}

def launch(shooter: Shooter) -> Projectile;

walker ShooterTick {
    has dt: float,
        world: World | None = None,
        fired: int = 0;

    can begin with World entry;

    can trigger with Shooter entry;
}

def move_direction(fields: dict[str, str]) -> Vec3;

def load_shooters(world: World, bsp: Bsp);
