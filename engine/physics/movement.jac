import math;
def unstick(collision: CollisionMap, origin: Vec3) -> Vec3;

obj MovementProfile {
    has max_speed: float = 320.0,
        gravity: float = 800.0,
        friction: float = 6.0,
        stop_speed: float = 100.0,
        edge_friction: float = 1.0,
        flat_friction: bool = False,
        water_friction: float = 1.0,
        friction_by_depth: bool = True,
        wade_friction: bool = True,
        accelerate: float = 10.0,
        air_accelerate: float = 1.0,
        air_speed_cap: float = 0.0,
        knockback_skid: bool = True,
        can_duck: bool = False,
        duck_speed: float = 80.0,
        duck_slows_air: bool = False,
        duck_needs_ground: bool = False,
        duck_top_drop: float = 16.0,
        duck_eye_height: float = 12.0,
        stand_eye_height: float = 26.0,
        wade_slowdown: float = 0.0,
        swim_scale: float = 0.5,
        swim_caps_wish: bool = True,
        swim_accelerate: float = 4.0,
        swim_adds_by_speed: bool = False,
        swim_steps: bool = False,
        swim_jump: bool = False,
        swim_jump_guarded: bool = False,
        kickoff_speed: float = 180.0,
        jump_speed: float = 270.0,
        jump_adds: bool = False,
        jump_at_least: bool = False,
        jump_before_friction: bool = False,
        land_hold: bool = False,
        follow_ground: bool = True,
        air_step: bool = False,
        wet_step: bool = False,
        rise_needs_ground: bool = False,
        prefer_step: bool = False,
        wall_friction: bool = False,
        water_jump_low: float = 4.0,
        water_jump_high: float = 20.0,
        water_jump_reach: float = 30.0,
        water_jump_push: float = 50.0,
        water_jump_lift: float = 350.0,
        water_jump_into_wall: bool = False,
        water_jump_pitched: bool = False,
        water_jump_holds: bool = False,
        climbs_ladders: bool = False,
        ladder_speed: float = 200.0,
        ladder_side_speed: float = 25.0,
        current_speed: float = 0.0,
        conveyor_speed: float = 0.0,
        flight_friction: float = 3.0,
        fly_accelerate: float = 8.0,
        scaled_command: bool = False;
    def command_speed(
        forward: float, side: float, up: float, vertical: bool, full: float, top: float
    ) -> float;
}

def movement_profile(game: str) -> MovementProfile;

obj Motion {
    has pos: Vec3,
        velocity: Vec3,
        stepped: float = 0.0,
        wall: Vec3 | None = None;
}

def clip_velocity(velocity: Vec3, normal: Vec3) -> Vec3;

def slide(collision: CollisionMap, pos: Vec3, velocity: Vec3, dt: float) -> Motion;
def step_slide(
    collision: CollisionMap,
    pos: Vec3,
    velocity: Vec3,
    dt: float,
    grounded: bool,
    air_step: bool = False,
    rise_needs_ground: bool = False,
    prefer_step: bool = False,
) -> Motion;

walker MovePlayer {
    has collision: CollisionMap,
        wish: Vec3 = Vec3(),
        jump: bool = False,
        water_depth: int = 0,
        swim_wish: Vec3 = Vec3(),
        command: Vec3 = Vec3(),
        current: Vec3 = Vec3(),
        command_full: float = 0.0,
        profile: MovementProfile = MovementProfile(),
        dt: float = 1.0 / 120.0,
        jumped: bool = False,
        water_jumped: bool = False,
        climbing: bool = False,
        landed: float = 0.0,
        stepped: float = 0.0;

    can integrate with Player entry;
    def walk(body: Player, pos: Vec3, haste: float);
    def swim(body: Player, pos: Vec3, haste: float);
    def fly(body: Player, pos: Vec3, haste: float);
    def apply_friction(
        body: Player, pos: Vec3, grounded: bool, swimming: bool, flying: bool = False
    );
    def at_edge(pos: Vec3, velocity: Vec3) -> bool;
    def accelerate(
        body: Player, direction: Vec3, wish_speed: float, accel: float, cap: float = 0.0
    );
    def on_ladder(body: Player, pos: Vec3) -> bool;
    def ladder_wish(body: Player, wish: Vec3) -> Vec3;
    def rub_wall(body: Player, moved: Motion);
    def follow_ground(start: Vec3, moved: Motion) -> Motion;
    def take_off(body: Player);
    def check_water_jump(body: Player, pos: Vec3) -> bool;
    def water_jump_move(body: Player, pos: Vec3);
}

walker SetStance {
    has collision: CollisionMap,
        profile: MovementProfile,
        crouch: bool,
        dt: float;

    can update with Player entry;
}
