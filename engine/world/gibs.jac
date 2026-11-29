import math;

obj GibRule {
    has threshold: int = 0,
        head: str = "",
        pieces: list[str] = [],
        sound: str = "",
        style: str = "q1";
}

edge GibsInto: Entity --> ModelResource {
    has count: int = 1,
        head: bool = False;
}

edge HasGib: World --> Gib {}

node Gib(Entity) {
    has velocity: Vec3 = Vec3(),
        spin: Vec3 = Vec3(),
        remaining: float = 15.0,
        lasting: bool = False,
        backoff: float = 1.5,
        damping: float = 1.0,
        stop_speed: float = 60.0,
        toss: bool = False,
        resting: bool = False,
        visual: Visual = Visual();
}

obj GibDice {
    has seed: int = 1;

    def roll -> float;

    def signed -> float;
}

def gib_velocity(style: str, overkill: int, dice: GibDice) -> Vec3;
def gibs_at(rule: GibRule | None, health: int) -> bool;
def launch_gib(
    world: World,
    victim: Entity,
    model: ModelResource,
    rule: GibRule,
    origin: Vec3,
    overkill: int,
    dice: GibDice,
    head: bool = False,
    base: Vec3 = Vec3(),
) -> Gib;
def throw_gibs(
    world: World,
    victim: Entity,
    rule: GibRule,
    origin: Vec3,
    overkill: int,
    seed: int,
    base: Vec3 = Vec3(),
) -> int;

walker GibTick {
    has collision: CollisionMap,
        dt: float,
        world: World | None = None;

    can begin with World entry;

    can fly with Gib entry;
}
