obj Surface {
    has center: Vec3,
        size: Vec3,
        color: list[int] = [200, 200, 200];
}

node World {
    has name: str = "dev",
        item_serial: int = 0;
}

node Area {
    has name: str,
        bounds: AABB,
        surfaces: list[Surface] = [],
        occupants: int = 0;
}

node BspArea(Area) {
    has index: int = 0,
        faces: list[int] = [];
}

edge Occupied: World --> Area {}

edge Portal: Area --> Area {
    has rect: AABB;
}

edge In: Entity --> Area {}

node Entity {
    has pos: Vec3 = Vec3(),
        yaw: float = 0.0,
        pitch: float = 0.0,
        tick_pose: TickPose = TickPose();
}

node Actor(Entity) {
    has health: int = 100,
        max_health: int = 100,
        armor: int = 0,
        armor_capacity: int = 200,
        armor_ratio: float = 0.0,
        inventory: Inventory = Inventory(),
        killer: Actor | None = None,
        death_means: str = "",
        death_overkill: int = 0,
        hurt_by: Actor | None = None,
        hurt_means: str = "",
        hits_landed: int = 0;
}

node Player(Actor) {
    has god_mode: bool = False,
        velocity: Vec3 = Vec3(),
        grounded: bool = False,
        teleport_cooldown: float = 0.0,
        teleport_hold: float = 0.0,
        crouched: bool = False,
        walk_speed: float = 320.0,
        water_depth: int = 0,
        liquid_kind: int = 0,
        water_current: Vec3 = Vec3(),
        air_remaining: float = 12.0,
        drown_damage: int = 2,
        hazard_wait: float = 0.0,
        knockback_time: float = 0.0,
        jump_held: bool = False,
        fall_speed: float = 0.0,
        water_jump_time: float = 0.0,
        land_time: float = 0.0,
        teleport_time: float = 0.0,
        damage_blood: int = 0,
        damage_armor: int = 0,
        damage_from: Vec3 | None = None;
    def immerse(immersed: Immersion);
}

walker ThinkPass {
    has dt: float = 0.05,
        entities_visited: int = 0;

    can start with World entry;
    can at_area with Area entry;
    can at_entity with Entity entry;
}

walker VisPass {
    has eye: Vec3 = Vec3(),
        facing: Vec3 = Vec3(x=1.0),
        visible: list[Area] = [],
        seen: list[Area] = [];

    can flood with Area entry;
}

def portal_visible(eye: Vec3, facing: Vec3, rect: AABB) -> bool;
def area_containing(world: World, p: Vec3) -> Area | None;
def area_of(ent: Entity) -> Area | None;
def move_to_area(ent: Entity, new_area: Area);
def index_occupancy(area: Area);
