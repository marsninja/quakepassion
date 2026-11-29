edge HasBrush: World --> BrushObject {}

node BrushObject {
    has model: int,
        kind: str,
        center: Vec3,
        active: bool = True,
        destroyed: bool = False,
        health: int = 100,
        damage: int = 0,
        shootable: bool = False,
        toggle: bool = False,
        spawn_only: bool = False,
        usable: bool = True,
        alternate: bool = False,
        faces: list[int] = [],
        hulls: list[int] = [],
        hidden: list[bool] = [],
        activation: Signal = Signal();
}

def show_brush(brush: BrushObject, active: bool, bsp: Bsp, collision: CollisionMap);
def load_brushes(world: World, bsp: Bsp, collision: CollisionMap);
def destroy_brush(
    world: World,
    brush: BrushObject,
    bsp: Bsp,
    collision: CollisionMap,
    player: Player,
    state: CombatState,
    credit: bool,
);

walker BrushTick {
    has bsp: Bsp,
        collision: CollisionMap,
        player: Player,
        state: CombatState,
        world: World | None = None;

    can begin with World entry;

    can use with BrushObject entry;
}

walker ShootBrush {
    has model: int,
        amount: int,
        bsp: Bsp,
        collision: CollisionMap,
        player: Player,
        state: CombatState,
        world: World | None = None;

    can begin with World entry;

    can hit with BrushObject entry;
}

walker BlastBrush {
    has origin: Vec3,
        amount: int,
        radius: float,
        bsp: Bsp,
        collision: CollisionMap,
        player: Player,
        state: CombatState,
        energy_burst: bool = False,
        world: World | None = None;

    can begin with World entry;

    can hit with BrushObject entry;
}
