import math;

obj ViewPlacement {
    has eye: Vec3 = Vec3(),
        yaw: float = 0.0,
        pitch: float = 0.0,
        roll: float = 0.0,
        gun: Vec3 = Vec3(),
        gun_yaw: float = 0.0,
        gun_pitch: float = 0.0,
        gun_roll: float = 0.0;
}

obj ViewBase {
    has eye: Vec3 = Vec3(),
        yaw: float = 0.0,
        pitch: float = 0.0,
        kick_pitch: float = 0.0,
        kick_roll: float = 0.0,
        punch: float = 0.0,
        dip: float = 0.0,
        barred: bool = True;
}

def:priv up_radians(degrees: float) -> float;
def:priv quake_pitch(pitch: float) -> float;

def:priv flat_speed(velocity: Vec3) -> float;

obj ViewSway {
    def reset;
    def recoil(back: float, shake: float, twist: list[float]);
    def tick(player: Player, moving: bool, dt: float);
    def landed;
    def place(player: Player, base: ViewBase, clock: float, share: float) -> ViewPlacement;
}

def q1_view_bob(clock: float, speed: float) -> float;
def q1_view_roll(yaw: float, velocity: Vec3) -> float;

obj Q1ViewSway(ViewSway) {
    def place(player: Player, base: ViewBase, clock: float, share: float) -> ViewPlacement;
}

obj Q2ViewFrame {
    has lift: float = 0.0,
        pitch: float = 0.0,
        yaw: float = 0.0,
        roll: float = 0.0,
        kick: Vec3 = Vec3(),
        gun_pitch: float = 0.0,
        gun_yaw: float = 0.0,
        gun_roll: float = 0.0;

    def blend(other: Q2ViewFrame, share: float) -> Q2ViewFrame;
}

obj Q2ViewSway(ViewSway) {
    has kick_back: float = 0.0,
        kick_shake: float = 0.0,
        kick_twist: list[float] = [],
        dice: int = 1,
        bobtime: float = 0.0,
        bobmove: float = 0.0,
        frame_clock: float = 0.0,
        old_yaw: float = 0.0,
        old_pitch: float = 0.0,
        started: bool = False,
        last: Q2ViewFrame = Q2ViewFrame(),
        current: Q2ViewFrame = Q2ViewFrame(),
        share_was: float = 0.0;

    def reset;

    def recoil(back: float, shake: float, twist: list[float]);
    def crandom -> float;

    def tick(player: Player, moving: bool, dt: float);
    def server_frame(player: Player) -> Q2ViewFrame;
    def place(player: Player, base: ViewBase, clock: float, share: float) -> ViewPlacement;
}

obj Q3ViewSway(ViewSway) {
    has cycle: float = 0.0,
        cycle_was: float = 0.0;

    def reset;

    def tick(player: Player, moving: bool, dt: float);

    def landed;
    def place(player: Player, base: ViewBase, clock: float, share: float) -> ViewPlacement;
}

def view_sway_for(game: str) -> ViewSway;
