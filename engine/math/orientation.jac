import math;

obj Basis {
    has forward: Vec3,
        left: Vec3,
        up: Vec3;

    def apply(value: Vec3) -> Vec3;

    def inverse(value: Vec3) -> Vec3;
}

def model_basis(yaw: float, pitch: float, roll: float = 0.0) -> Basis;
def quake_basis(angles: Vec3) -> Basis;
def change_yaw(current: float, ideal: float, speed: float) -> float;
def blend_basis(start: Basis | None, finish: Basis | None, share: float) -> Basis | None;
