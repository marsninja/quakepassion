import math;

obj Vec3 {
    has x: float = 0.0,
        y: float = 0.0,
        z: float = 0.0;

    def add(o: Vec3) -> Vec3;
    def sub(o: Vec3) -> Vec3;
    def scale(s: float) -> Vec3;
    def dot(o: Vec3) -> float;
    def cross(o: Vec3) -> Vec3;
    def length -> float;
    def normalized -> Vec3;
    def lerp(o: Vec3, t: float) -> Vec3;
}

def forward_from(yaw: float, pitch: float) -> Vec3;
def right_from(yaw: float) -> Vec3;
