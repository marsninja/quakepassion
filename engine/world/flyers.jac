node Flyer(Entity) {
    has model: str,
        speed: float = 300.0,
        target: str = "",
        running: bool = False,
        pause: float = 0.0,
        heading: Vec3 = Vec3(),
        visual: Visual = Visual(),
        activation: Signal = Signal();
}

node Bomb(Entity) {
    has damage: int = 1000,
        falling: bool = False,
        burst: bool = False,
        velocity: Vec3 = Vec3(),
        visual: Visual = Visual(),
        activation: Signal = Signal();
}

edge HasFlyer: World --> Flyer {}

edge HasBomb: World --> Bomb {}

edge Bound: Flyer --> TrackPoint {}

def:priv entity_point(fields: dict[str, str]) -> Vec3;
def load_flyers(world: World, bsp: Bsp);

walker FlyerTick {
    has player: Player,
        collision: CollisionMap,
        state: CombatState,
        dt: float,
        world: World | None = None;

    can begin with World entry;

    can fly with Flyer entry;

    can drop with Bomb entry;
}
