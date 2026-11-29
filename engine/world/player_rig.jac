import math;

glob ANIM_BOTH_DEATH1: int = 0,
     ANIM_TORSO_GESTURE: int = 6,
     ANIM_TORSO_ATTACK: int = 7,
     ANIM_TORSO_ATTACK2: int = 8,
     ANIM_TORSO_DROP: int = 9,
     ANIM_TORSO_RAISE: int = 10,
     ANIM_TORSO_STAND: int = 11,
     ANIM_TORSO_STAND2: int = 12,
     ANIM_LEGS_WALKCR: int = 13,
     ANIM_LEGS_WALK: int = 14,
     ANIM_LEGS_RUN: int = 15,
     ANIM_LEGS_BACK: int = 16,
     ANIM_LEGS_SWIM: int = 17,
     ANIM_LEGS_JUMP: int = 18,
     ANIM_LEGS_LAND: int = 19,
     ANIM_LEGS_JUMPB: int = 20,
     ANIM_LEGS_LANDB: int = 21,
     ANIM_LEGS_IDLE: int = 22,
     ANIM_LEGS_IDLECR: int = 23,
     ANIM_LEGS_TURN: int = 24,
     ANIM_LEGS_BACKCR: int = 25,
     ANIM_LEGS_BACKWALK: int = 26;

glob RIG_TIMER_LAND: float = 0.13,
     RIG_TIMER_GESTURE: float = 2.294;

glob RIG_MOVE_OFFSETS: list[float] = [0.0, 22.0, 45.0, -22.0, 0.0, 22.0, -45.0, -22.0];
def rig_clips(rows: list[list[float]]) -> list[AnimationClip];
def dress_rig(
    clips: list[AnimationClip],
    lower: ModelResource,
    upper: ModelResource,
    head: ModelResource,
    seed: int = 1,
) -> PlayerRig;
def hold_kit(rig: PlayerRig, kit: WeaponKit | None);
def reset_rig(rig: PlayerRig, yaw: float);
def run_lerp_frame(
    clips: list[AnimationClip], lf: LerpFrame, anim: int, toggle: int, now: float, speed: float
);
def angle_delta(a: float, b: float) -> float;
def swing_angle(
    destination: float,
    tolerance: float,
    clamp: float,
    speed: float,
    angle: float,
    swinging: bool,
    dt: float,
) -> tuple[float, bool];
def movement_dir(forward: int, right: int, previous: int) -> int;

def rig_random(rig: PlayerRig) -> float;

walker PoseRig {
    has dt: float,
        grounded: bool = True,
        velocity: Vec3 = Vec3(),
        wish: Vec3 = Vec3(),
        yaw: float = 0.0,
        pitch: float = 0.0,
        water_depth: int = 0,
        crouched: bool = False,
        walking: bool = False,
        alive: bool = True,
        health: int = 100,
        hurt: bool = False,
        switching: str = "",
        ready: bool = True,
        shots: int = -1,
        gesture: bool = False,
        haste: bool = False,
        gibbed: bool = False,
        sounds: list[str] = [];

    can pose with PlayerRig entry;
    def start_legs(rig: PlayerRig, anim: int, force: bool = False);
    def continue_legs(rig: PlayerRig, anim: int);

    def start_torso(rig: PlayerRig, anim: int);
    def continue_torso(rig: PlayerRig, anim: int);
    def animate_legs(rig: PlayerRig);
    def animate_torso(rig: PlayerRig);
    def spin_barrel(rig: PlayerRig);
    def turn_parts(rig: PlayerRig, view_yaw: float, view_pitch: float);
}

def rig_sound(rig: PlayerRig, cue: str) -> str;
def rig_sound_paths(rig: PlayerRig) -> list[str];
