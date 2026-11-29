import math;

obj MoverRamp {
    has accel: float,
        decel: float,
        current_speed: float = 0.0,
        next_speed: float = 0.0,
        move_speed: float = 0.0,
        decel_distance: float = 0.0,
        heading: int = 0,
        frame_left: float = 0.0;
}

glob RAMP_FRAME: float = 0.1;
def q2_mover_ramp(kind: str, fields: dict[str, str], speed: float) -> MoverRamp | None;
def acceleration_distance(target: float, rate: float) -> float;
def calc_accelerated_move(ramp: MoverRamp, speed: float, remaining: float);
def accelerate(ramp: MoverRamp, speed: float, remaining: float);
def accel_think(ramp: MoverRamp, speed: float, remaining: float);
def ramp_step(ramp: MoverRamp, direction: int, remaining: float, speed: float, dt: float) -> float;
def ramp_rest(ramp: MoverRamp);
