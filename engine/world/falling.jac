node FallingObject {
    has model: int,
        faces: list[int] = [],
        hulls: list[int] = [],
        origins: list[Vec3] = [],
        bounds: AABB = AABB(mins=Vec3(), maxs=Vec3()),
        damage: int = 100,
        drop: float = 0.0,
        velocity: float = 0.0,
        falling: bool = False,
        landed: bool = False,
        hidden: bool = False,
        release: float = 0.2,
        activation: Signal = Signal();
}

edge HasFallingObject: World --> FallingObject {}

def load_falling_objects(world: World, bsp: Bsp, collision: CollisionMap);

walker FallingTick {
    has bsp: Bsp,
        collision: CollisionMap,
        player: Player,
        state: CombatState,
        dt: float,
        world: World | None = None;

    can begin with World entry;
    def floor_gap(piece: FallingObject) -> float;

    can fall with FallingObject entry;
    def crush(piece: FallingObject);
}
