edge HasHazard: World --> Hazard {}

node Hazard {
    has volume: CollisionMap,
        damage: int = 5,
        interval: float = 0.1,
        enabled: bool = True,
        toggle: bool = False,
        bypass_armor: bool = False,
        cooldown: float = 0.0,
        activation: Signal = Signal();
}

walker HazardTick {
    has player: Player,
        start: Vec3,
        finish: Vec3,
        dt: float,
        touching: bool = True,
        top_drop: float = 0.0,
        dealt: int = 0,
        eye_height: float = 22.0,
        opponents: list[Opponent] = [];

    can begin with World entry;

    can contact with Hazard entry;
}

def load_hazards(world: World, bsp: Bsp);
