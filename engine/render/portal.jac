import from raylib {
    GetRenderHeight,
    GetRenderWidth,
    rlClearColor,
    rlClearScreenBuffers,
    rlDisableFramebuffer,
    rlEnableFramebuffer,
    rlFramebufferAttach,
    rlFramebufferComplete,
    rlGetMatrixModelview,
    rlLoadFramebuffer,
    rlLoadTextureDepth,
    rlSetCullFace,
    rlUnloadFramebuffer,
    rlViewport,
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
