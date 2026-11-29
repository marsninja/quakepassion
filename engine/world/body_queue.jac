glob BODY_QUEUE_SIZE: int = 8;

node Corpse(Entity) {
    has body: PlayerRig = PlayerRig(),
        age: float = 0.0,
        order: int = 0,
        eye_height: float = 26.0,
        remains: int = 0,
        seed: int = 1,
        gibs: GibRule | None = None,
        burst_sound: Speaker | None = None;
}

edge HasCorpse: World --> Corpse {}

glob CONTENTS_NODROP: int = 2147483648;

node NoDropSpace {
    has volume: CollisionMap = CollisionMap();
}

edge HasNoDrop: World --> NoDropSpace {}

def load_no_drop(world: World, bsp: Bsp);
def in_no_drop(world: World, point: Vec3) -> bool;

def copy_lerp_frame(frame: LerpFrame) -> LerpFrame;
def leave_corpse(
    world: World,
    actor: Entity,
    rig: PlayerRig,
    remains: int = 0,
    gibs: GibRule | None = None,
    burst_sound: Speaker | None = None,
    eye_height: float = 26.0,
) -> Corpse | None;

def remove_corpse(world: World, corpse: Corpse);
def damage_corpse(world: World, corpse: Corpse, amount: int) -> bool;
def shootable(corpse: Corpse) -> bool;

walker CorpseTick {
    has dt: float,
        world: World | None = None;

    can begin with World entry;

    can settle with Corpse entry;
}
