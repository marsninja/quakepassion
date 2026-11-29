import math;

glob CONE_DEFAULT: float = 20.0,
     CONE_RIM: float = 4.0,
     CONE_LEAST: float = 1.0,
     CONE_MOST: float = 85.0;
def mangle_aim(words: str) -> Vec3 | None;
def cone_half(fields: dict[str, str]) -> float;

obj Cone {
    has aim: Vec3 = Vec3(z=-1.0),
        half: float = 20.0;
    def share(origin: Vec3, point: Vec3) -> int;
}

def spot_cone(fields: dict[str, str], origin: Vec3, target_at: Vec3 | None) -> Cone | None;
def square_to(aim: Vec3, wanted: Vec3) -> Vec3;
def cone_rim(origin: Vec3, cone: Cone, reach: float, count: int = 16) -> list[Vec3];
def cone_through(origin: Vec3, aim: Vec3, point: Vec3) -> float;
