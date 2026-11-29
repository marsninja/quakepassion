import from vendor.raylib {
    def rlLoadFramebuffer -> u32;
    def rlLoadTextureDepth(width: i32, height: i32, useRenderBuffer: bool) -> u32;
    def rlFramebufferAttach(
        fboId: u32, texId: u32, attachType: i32, texType: i32, mipLevel: i32
    ) -> None;
    def rlFramebufferComplete(id: u32) -> bool;
    def rlEnableFramebuffer(id: u32) -> None;
    def rlDisableFramebuffer -> None;
    def rlUnloadFramebuffer(id: u32) -> None;
    def rlClearColor(r: u8, g: u8, b: u8, a: u8) -> None;
    def rlClearScreenBuffers -> None;
    def rlGetMatrixModelview -> Matrix;
    def rlSetCullFace(mode: i32) -> None;
    def GetRenderWidth -> i32;
    def GetRenderHeight -> i32;
    def rlViewport(x: i32, y: i32, width: i32, height: i32) -> None;
}

import math;

obj PortalTarget {
    has frame: int = 0,
        color: int = 0,
        depth: int = 0,
        width: int = 0,
        height: int = 0;
    def prepare -> bool;
    def prepare_size(width: int, height: int) -> bool;

    def release;
    def begin(
        fov: float, origin: Vec3, forward: Vec3, up: Vec3, mirror: bool, normal: Vec3, dist: float
    );

    def finish;
}

def oblique_near_plane(projection: Matrix, view: Matrix, normal: Vec3, dist: float);
def draw_portal_view(
    target: PortalTarget,
    level: Level,
    world: World,
    quake: QuakeRenderer,
    models: ModelScene,
    effects: EffectScene,
    faces: list[int],
    eye: Vec3,
    yaw: float,
    pitch: float,
    fov: float,
    seconds: float,
    blend: TickBlend = TickBlend(),
    flares: FlareRenderer | None = None,
) -> bool;
