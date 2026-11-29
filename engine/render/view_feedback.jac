import math;

obj ScreenTint {
    has r: int,
        g: int,
        b: int,
        a: int;
}

obj ViewFeedback {
    has game: str = "",
        barred: bool = True,
        damage_color: Vec3 = Vec3(),
        damage_level: float = 0.0,
        kick_pitch: float = 0.0,
        kick_roll: float = 0.0,
        kick_time: float = 0.0,
        bonus: float = 0.0,
        fall_pitch: float = 0.0,
        fall_time: float = 0.0,
        land_drop: float = 0.0,
        land_time: float = 0.0,
        blob_x: float = 0.0,
        blob_y: float = 0.0,
        blob_value: float = 0.0,
        blob_time: float = 0.0,
        flashes: int = 0,
        flash_time: float = 0.0,
        step_z: float = 0.0,
        step_ready: bool = False,
        step_change: float = 0.0,
        step_time: float = 0.0,
        step_was: float = 0.0,
        carried: float = 0.0,
        carried_was: float = 0.0,
        duck_change: float = 0.0,
        duck_time: float = 0.0,
        duck_was: float = 0.0,
        sway: ViewSway = ViewSway();

    def reset(game: str);
    def take_damage(player: Player);
    def recoil(back: float, shake: float, twist: list[float]);
    def pickup;
    def landing(kick: float, drop: float);

    def advance(dt: float);
    def tick(player: Player, moving: bool, dt: float);
    def step(rise: float);
    def ride(rise: float);
    def climb(z: float, grounded: bool, dt: float, share: float = 1.0) -> float;
    def duck(change: float);
    def duck_offset -> float;
    def step_offset -> float;
    def status_flashes -> int;
    def kick_share -> float;
    def pitch -> float;

    def roll -> float;
    def eye_drop -> float;
    def place(
        player: Player,
        body: Vec3,
        grounded: bool,
        frame_dt: float,
        clock: float,
        share: float,
        punch: float,
        dead: bool = False,
        intermission: bool = False,
        collision: CollisionMap | None = None,
    ) -> ViewPlacement;
    def tints(liquid: int, submerged: bool) -> list[ScreenTint];
    def blob -> list[float];
}

def killer_yaw(player: Player) -> float;
def death_view(player: Player, game: str, eye: Vec3) -> ViewPlacement;
def third_person_view(
    eye: Vec3, yaw: float, pitch: float, collision: CollisionMap | None = None
) -> ViewPlacement;
