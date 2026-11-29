import math;

edge HasDoor: World --> Door {}

edge DoorLink: Door --> Door {}

edge DoorMember: Door --> Door {}

walker AssembleDoors {
    has members: list[Door] = [],
        ids: list[int] = [];

    can collect with Door entry;
}

edge Floods: Door --> LiquidVolume {}

node Door {
    has model: int,
        trigger: AABB,
        travel: Vec3,
        speed: float,
        hold_time: float,
        kind: str = "door",
        health: int = 0,
        max_health: int = 0,
        shared_health: bool = False,
        fire_on_start: bool = False,
        toggle: bool = False,
        contact_remaining: float = 0.0,
        rest: Vec3 = Vec3(),
        activation: Signal = Signal(),
        keys: list[str] = [],
        unlocked: bool = False,
        automatic: bool = True,
        monster_touch: bool = True,
        requested: bool = False,
        names: list[str] = [],
        enabled: bool = True,
        team: str = "",
        linkable: bool = True,
        bounds: AABB = AABB(mins=Vec3(), maxs=Vec3()),
        faces: list[int] = [],
        hulls: list[int] = [],
        origins: list[Vec3] = [],
        position: float = 0.0,
        state: str = "closed",
        remaining: float = 0.0,
        rotation: Vec3 = Vec3(),
        rest_angles: Vec3 = Vec3(),
        pivot: Vec3 = Vec3(),
        damage: int = 0,
        crusher: bool = False,
        crush_wait: float = 0.0,
        flooding: bool = False,
        entity: int = -1,
        reason: str = "",
        touch_message: str = "",
        message_wait: float = 0.0,
        talk: str = "",
        key_message: str = "",
        key_try: str = "",
        key_use: str = "",
        voices: list[str] = [],
        start_voice: Speaker | None = None,
        move_voice: Speaker | None = None,
        stop_voice: Speaker | None = None,
        voice_on_open: bool = False,
        voiced_state: str = "",
        shot_at_rest: bool = False,
        ramp: MoverRamp | None = None;
}

def mover_voices(game: str, kind: str, fields: dict[str, str]) -> list[str];
def mover_voice(world: World, game: str, path: str, looping: bool, origin: Vec3) -> Speaker | None;
def key_text(game: str, key: str, worldtype: int) -> str;
def touches_mover(leader: Door, origin: Vec3) -> bool;
def door_span(door: Door) -> float;

def door_turn(part: Door, position: float) -> Basis | None;
def flood_doors(world: World, liquids: LiquidSpace);
def apply_pose(part: Door, position: float, bsp: Bsp, collision: CollisionMap);

walker DoorTick {
    has bsp: Bsp,
        collision: CollisionMap,
        player_origin: Vec3,
        dt: float,
        touching: bool = True,
        player: Player | None = None,
        message: str = "",
        cues: list[str] = [],
        actors: list[Opponent] = [],
        origins: list[Vec3] = [],
        world: World | None = None,
        bodies: list[Pushable] = [],
        gathered: bool = False;
    def pushables -> list[Pushable];
    def obstruct(mover: Door, obstacle: Pushable);
    def voice(mover: Door);
    def crush(mover: Door, victim: Player);
    def blocked(mover: Door);

    can start with World entry;

    can advance with Door entry;
}

def overlaps(a: AABB, b: AABB) -> bool;
def door_start_bounds(game: str, part: Door) -> AABB;
def door_field(game: str, team: AABB) -> AABB;
def field_reach(game: str, field: AABB) -> AABB;

def door_direction(entity: MapEntity) -> Vec3;
def load_doors(world: World, bsp: Bsp, collision: CollisionMap, connect: bool = True);

def pose_doors(world: World, bsp: Bsp, collision: CollisionMap);

def union_bounds(a: AABB, b: AABB) -> AABB;

def connect_targets(world: World, bsp: Bsp);
def authored_cue(game: str, kind: str, fields: dict[str, str]) -> str;

def resolve_targets(world: World, bsp: Bsp, target: str) -> list[Signal];

def damage_button(button: Door, amount: int) -> bool;

def damage_mover(leader: Door, part: Door, amount: int) -> bool;
def door_parts(world: World) -> list[Door];
def door_starts_open(door: Door) -> bool;
