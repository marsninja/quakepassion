edge HasExit: World --> LevelExit {}

node LevelExit {
    has destination: str,
        activation: Signal = Signal(),
        volume: CollisionMap = CollisionMap(),
        contact: bool = False,
        intermission: bool = True,
        cooldown: float = 0.0;
}

walker ExitTick {
    has start: Vec3,
        finish: Vec3,
        dt: float,
        touching: bool = True,
        inventory: Inventory | None = None,
        request: str = "",
        intermission: bool = True,
        message: str = "",
        cues: list[str] = [];

    can begin with World entry;

    can check with LevelExit entry;
}

def exit_cinematic(request: str) -> str;
def exit_map(request: str) -> str;

def exit_spawn(request: str) -> str;
def load_exits(world: World, bsp: Bsp) -> CollisionMap;
