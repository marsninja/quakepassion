import math;

glob STEPSIZE: float = 18.0;

glob NO_DIRECTION: float = -1.0;
def anglemod(angle: float) -> float;
def vectoyaw(direction: Vec3) -> float;

node MonsterBody(Player) {
    has eye_height: float = 22.0,
        own_hull: bool = False,
        rule: OpponentRule = OpponentRule(),
        ideal_yaw: float = 0.0,
        partial_ground: bool = False,
        sliding: bool = False,
        lefty: bool = False,
        step_random: int = 0,
        stride_to: Vec3 = Vec3(),
        stride_at: Vec3 = Vec3(),
        stride_time: float = 0.0,
        turn_to: float = 0.0,
        turn_at: float = 0.0,
        step_due: bool = False,
        step_frame: int = -1;
    def standing -> Vec3;
    def shifted -> bool;
    def facing -> float;
    def settle;
    def stride(start: Vec3, seconds: float);
    def advance(dt: float);
    def solid_box -> AABB;
}

obj StepSpace {
    has collision: CollisionMap,
        game: str = "",
        mins: Vec3 = Vec3(x=-16.0, y=-16.0, z=-24.0),
        maxs: Vec3 = Vec3(x=16.0, y=16.0, z=32.0),
        solids: list[AABB] = [],
        liquids: LiquidProbe | None = None,
        water_level: int = 0,
        chasing: bool = False,
        seek_z: float = 0.0,
        seek_client: bool = True;
}

def:priv step_rand(body: MonsterBody, sides: int) -> int;
def sweep_entry(start: Vec3, finish: Vec3, mins: Vec3, maxs: Vec3, solid: AABB) -> float;
def sweep_normal(start: Vec3, finish: Vec3, mins: Vec3, maxs: Vec3, solid: AABB) -> Vec3;
def touching_face(point: Vec3, normal: Vec3, mins: Vec3, maxs: Vec3, solid: AABB) -> Vec3;
def:priv drop_trace(space: StepSpace, body: MonsterBody, start: Vec3, finish: Vec3) -> Trace;
def:priv feet_wet(space: StepSpace, origin: Vec3) -> bool;
def:priv check_bottom(space: StepSpace, body: MonsterBody) -> bool;
def:priv movestep(space: StepSpace, body: MonsterBody, move: Vec3) -> bool;
def:priv turn_ideal(body: MonsterBody);
def:priv step_direction(space: StepSpace, body: MonsterBody, yaw: float, dist: float) -> bool;
def:priv new_chase_dir(space: StepSpace, body: MonsterBody, goal: Vec3, dist: float);
def:priv close_enough(body: MonsterBody, goal: AABB, dist: float) -> bool;
def:priv can_step(body: MonsterBody) -> bool;

walker WalkMove {
    has space: StepSpace,
        yaw: float,
        dist: float,
        moved: bool = False;

    can walk with MonsterBody entry;
}

walker SlideMove {
    has space: StepSpace,
        yaw: float,
        dist: float;
    def sidestep(body: MonsterBody, yaw: float) -> bool;

    can strafe with MonsterBody entry;
}

walker MoveToGoal {
    has space: StepSpace,
        dist: float,
        goal: Vec3,
        near: AABB | None = None;

    can chase with MonsterBody entry;
}
