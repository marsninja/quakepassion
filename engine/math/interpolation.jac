import math;

glob TELEPORT_SPAN: float = 100.0;

obj TickPose {
    has pos: Vec3 = Vec3(),
        yaw: float = 0.0,
        pitch: float = 0.0,
        tick: int = -1;

    def capture(pos: Vec3, yaw: float, pitch: float, tick: int);
    def settle;
}

obj TickBlend {
    has tick: int = -1,
        alpha: float = 1.0;
    def share(pose: TickPose, now: Vec3) -> float;
    def place(pose: TickPose, now: Vec3) -> Vec3;
    def turn(pose: TickPose, now: Vec3, yaw: float) -> float;

    def tilt(pose: TickPose, now: Vec3, pitch: float) -> float;
}

def lerp_radians(start: float, finish: float, share: float) -> float;
