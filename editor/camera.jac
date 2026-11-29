import math;

glob CAMERA_PITCH_LIMIT: float = 1.55;

obj EditCamera {
    has eye: Vec3 = Vec3(),
        yaw: float = 0.0,
        pitch: float = 0.0,
        fov: float = 73.74,
        span: float = 0.0,
        bounded: bool = False,
        depth_low: float = 0.0,
        depth_high: float = 0.0;

    def forward -> Vec3;

    def right -> Vec3;

    def up -> Vec3;
    def depth_axis -> Vec3;
    def oblique -> bool;
    def out_of_depth(low: Vec3, high: Vec3) -> bool;
    def turn(yaw: float, pitch: float);
    def orbit(pivot: Vec3, yaw: float, pitch: float);
    def look_from(stand: Vec3, target: Vec3);
    def fly(ahead: float, side: float, rise: float);
    def slope -> float;
    def ray(view: Rect, x: int, y: int) -> Vec3;
    def sight(view: Rect, x: int, y: int) -> list[Vec3];
    def pan(view: Rect, dx: int, dy: int);
    def zoom(factor: float);
    def project(view: Rect, point: Vec3) -> list[int] | None;
    def frame(center: Vec3, radius: float);
}

def ray_enters_box(start: Vec3, direction: Vec3, low: Vec3, high: Vec3) -> float;
def axis_camera(kind: str, span: float = 1024.0) -> EditCamera;
def depth_cut(lens: EditCamera) -> list[float];
def depth_of(lens: EditCamera, point: Vec3) -> float;
