import math;

edge HasTarget: World --> TargetEvent {}

node TargetEvent {
    has kind: str,
        origin: Vec3 = Vec3(),
        direction: Vec3 = Vec3(x=1.0),
        damage: int = 0,
        count: int = 0,
        speed: float = 200.0,
        message: str = "",
        primary: bool = False,
        on: bool = False,
        color: str = "laser_red",
        diameter: float = 4.0,
        remaining: float = 0.0,
        clock: float = 0.0,
        random_state: int = 1,
        speaker: Speaker | None = None,
        gifts: list[int] = [],
        mins: Vec3 = Vec3(),
        maxs: Vec3 = Vec3(),
        activation: Signal = Signal();

    def random -> float;
}

edge HasHelp: World --> HelpComputer {}

node HelpComputer {
    has primary: str = "",
        secondary: str = "",
        changed: int = 0,
        unread: int = 0;
}

def help_for(world: World) -> HelpComputer;
def carry_help(source: World, destination: World);
def help_field(text: str) -> str;

def help_text(field: str) -> str;

walker TargetTick {
    has player: Player,
        collision: CollisionMap,
        state: CombatState,
        dt: float,
        clock: float = 0.0,
        world: World | None = None,
        message: str = "",
        cues: list[str] = [];

    can begin with World entry;
    can remind with HelpComputer entry;

    def kill_inside(box: TargetEvent, world: World);

    can act with TargetEvent entry;
    def quake(event: TargetEvent);
    def laser(event: TargetEvent, world: World);
}

def target_origin(fields: dict[str, str]) -> Vec3;

def load_targets(world: World, bsp: Bsp);
