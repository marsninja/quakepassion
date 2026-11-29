import math;

glob CROUCH_MINS: Vec3 = Vec3(x=-15.0, y=-15.0, z=-24.0),
     CROUCH_MAXS: Vec3 = Vec3(x=15.0, y=15.0, z=8.0);
def mover_offset(collision: CollisionMap, model: int) -> Vec3;
def model_box(bsp: Bsp, collision: CollisionMap, model: int) -> AABB | None;
def activator_movedir(angle: float) -> Vec3;
def brush_model(fields: dict[str, str]) -> int;
def reachable_area_below(
    mesh: NavMesh, start: Vec3, depth: float, last: bool = False
) -> tuple[int, Vec3];
def touch_distance(box: AABB, movedir: Vec3, with_body: bool) -> float;
def pressed_box(goal: BotGoal, movedir: Vec3);
def button_goal(
    fields: dict[str, str],
    model: int,
    bsp: Bsp,
    collision: CollisionMap,
    mesh: NavMesh,
    origin: Vec3,
    eye: Vec3,
    area: int,
    found: ActivateGoal,
) -> bool;
def door_goal(
    model: int, bsp: Bsp, collision: CollisionMap, origin: Vec3, area: int, found: ActivateGoal
) -> bool;
def trigger_goal(
    model: int, bsp: Bsp, collision: CollisionMap, mesh: NavMesh, found: ActivateGoal
) -> bool;

walker FindActivator {
    has model: int,
        bsp: Bsp,
        collision: CollisionMap,
        mesh: NavMesh,
        origin: Vec3,
        eye: Vec3,
        area: int,
        flags: int,
        now: float,
        top: ActivateGoal | None = None,
        found: ActivateGoal = ActivateGoal(goal=BotGoal(origin=Vec3(), area=0)),
        entity: int = 0,
        resolved: bool = False,
        trail: list[tuple[Signal, int]] = [],
        resume: int = 0;

    can begin with World entry;
    def entity_of(model: int) -> int;
    can obstacle with Door entry;
    def store_areas;
    def sources(signal: Signal) -> list[Signal];
    def at_it_already -> bool;
    def within_reach -> bool;
    can activators with Signal entry;
}

def activate_weapon(armed: list[int]) -> int;
