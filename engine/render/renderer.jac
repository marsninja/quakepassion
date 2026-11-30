import os;

import from raylib {
    Shader as BatchShader,
    BeginDrawing,
    BeginMode3D,
    BeginScissorMode,
    BeginShaderMode,
    Camera3D,
    ClearBackground,
    ClearWindowState,
    CloseWindow,
    Color,
    DrawCube,
    DrawCubeWires,
    DrawFPS,
    DrawLine3D,
    DrawRectangle,
    DrawText,
    EndDrawing,
    EndMode3D,
    EndScissorMode,
    EndShaderMode,
    ExportImage,
    GetCurrentMonitor,
    GetFrameTime,
    GetMonitorHeight,
    GetMonitorPosition,
    GetMonitorWidth,
    GetRenderHeight,
    GetRenderWidth,
    GetScreenHeight,
    GetScreenWidth,
    GetTime,
    InitWindow,
    IsWindowReady,
    IsWindowResized,
    LoadShaderFromMemory,
    MemFree,
    Image as ScreenImage,
    SetConfigFlags,
    SetExitKey,
    SetTargetFPS,
    SetWindowMinSize,
    SetWindowPosition,
    SetWindowSize,
    SetWindowState,
    TakeScreenshot,
    UnloadShader,
    Vector2,
    Vector3,
    WaitTime,
    WindowShouldClose,
    rlDisableWireMode,
    rlDrawCall,
    rlDrawRenderBatchActive,
    rlEnableWireMode,
    rlLoadRenderBatch,
    rlReadScreenPixels,
    rlRenderBatch,
    rlSetClipPlanes,
    rlSetMatrixProjection,
    rlSetRenderBatchActive,
    rlUnloadRenderBatch,
    rlVertexBuffer,
    rlViewport,
}

import math;

glob SMOKE_VIDEO: str = "set vid_fullscreen 0\nset vid_width 1280\nset vid_height 720\n";

glob FOV_DEGREES: float = 72.0,
     CAMERA_PERSPECTIVE: int = 0;

glob BATCH_BUFFERS: int = 64,
     BATCH_ELEMENTS: int = 2048;

glob BATCH_ATTRIBUTES_VS: str = "#version 330\n"
         "in vec3 vertexPosition; in vec2 vertexTexCoord; in vec3 vertexNormal; in vec4 "
         "vertexColor; uniform mat4 mvp; out vec4 shade;\n"
         "void main(){ shade=vertexColor+vec4(vertexNormal,vertexTexCoord.x); "
         "gl_Position=mvp*vec4(vertexPosition,1.0); }\n",
     BATCH_ATTRIBUTES_FS: str = "#version 330\n"
         "in vec4 shade; out vec4 finalColor;\n"
         "void main(){ finalColor=shade; }\n";

glob FRAME_SPIN: float = 0.005;

glob WINDOW_RESIZABLE_FLAG: int = 4,
     WINDOW_HIGHDPI_FLAG: int = 8192,
     WINDOW_UNDECORATED_FLAG: int = 8,
     WINDOW_HIDDEN_FLAG: int = 128;

obj RenderCvars {
    has fov: Cvar = Cvar(
            name="fov",
            reset_text="90",
            kind="float",
            low=10.0,
            high=170.0,
            flags=CVAR_ARCHIVE,
            aliases=["cg_fov"],
            description="horizontal field of view at 4:3; wider screens see more",
        ),
        maxfps: Cvar = Cvar(
            name="host_maxfps",
            reset_text="0",
            kind="int",
            low=0.0,
            high=1000.0,
            flags=CVAR_ARCHIVE,
            aliases=["cl_maxfps", "com_maxfps"],
            description="frame rate cap (0: uncapped)",
        ),
        novis: Cvar = Cvar(
            name="r_novis",
            reset_text="0",
            kind="bool",
            flags=CVAR_ARCHIVE,
            description="draw every area, ignoring the PVS",
        ),
        width: Cvar = Cvar(
            name="vid_width",
            reset_text="1280",
            kind="int",
            low=320.0,
            high=16384.0,
            flags=CVAR_ARCHIVE,
            aliases=["r_customwidth"],
            description="windowed width",
        ),
        height: Cvar = Cvar(
            name="vid_height",
            reset_text="720",
            kind="int",
            low=240.0,
            high=16384.0,
            flags=CVAR_ARCHIVE,
            aliases=["r_customheight"],
            description="windowed height",
        ),
        fullscreen: Cvar = Cvar(
            name="vid_fullscreen",
            reset_text="0",
            kind="bool",
            flags=CVAR_ARCHIVE,
            aliases=["r_fullscreen"],
            description="fill the monitor at its desktop resolution (vid_restart or alt+enter "
                "applies it)",
        ),
        subdivisions: Cvar = Cvar(
            name="r_subdivisions",
            reset_text="4",
            kind="float",
            low=1.0,
            high=80.0,
            flags=CVAR_ARCHIVE,
            description="how far a Q3 curve may lie from its drawn surface, in units (from the "
                "next map)",
        ),
        lod_curve_error: Cvar = Cvar(
            name="r_lodCurveError",
            reset_text="250",
            kind="float",
            flags=CVAR_ARCHIVE,
            description="how much error a Q3 curve may show per unit of distance before rows and "
                "columns are left out",
        ),
        highdpi: Cvar = Cvar(
            name="vid_highdpi",
            reset_text="1",
            kind="bool",
            flags=CVAR_ARCHIVE,
            description="render at the display's full pixel density (from the next start)",
        );
}

obj Renderer {
    has cvars: RenderCvars = RenderCvars(),
        frame_due: float = 0.0,
        fov: float = 73.74,
        width: int = 1280,
        height: int = 720,
        title: str = "QuakePassion",
        batch: Pinned[rlRenderBatch] | None = None,
        cubes: CubeBatch = CubeBatch(),
        view_span: float = 0.0,
        view_width: int = 1,
        view_height: int = 1;
    def declare(shell: Shell);
    def set_frame_limit(fps: int);
    def pace_frame;
    def open_window;
    def sync;
    def apply_video;
    def should_close -> bool;
    def frame_time -> float;
    def begin_frame(eye: Vec3, yaw: float, pitch: float, roll: float = 0.0);
    def begin_screen;
    def begin_views;
    def begin_view(
        x: int,
        y: int,
        width: int,
        height: int,
        eye: Vec3,
        yaw: float,
        pitch: float,
        span: float = 0.0,
    );
    def view_depth(near: float, far: float);
    def end_view;
    def clear_rect(x: int, y: int, width: int, height: int);
    def wire(on: bool);
    def draw_area(area: Area);
    def end_scene;

    def draw_overlay(lines: list[str]);
    def draw_opponents(world: World, height: float, blend: TickBlend = TickBlend());
    def draw_message(message: str);
    def draw_loading(name: str, stage: str = "", share: float = -1.0);
    def draw_combat(state: CombatState, arena: bool, ammo: int = -1, score: str = "");
    def draw_scoreboard(title: str, lines: list[str], footer: str);
    def draw_projectiles(
        world: World, hidden_effects: list[str] = [], blend: TickBlend = TickBlend()
    );
    def draw_terminal(message: str);
    def draw_finale(text: str, prompt: str);
    def draw_keys(message: str);
    def draw_status(health: int, armor: int, shells: int = 0, arena: bool = False);
    def draw_aim(state: CombatState, crosshair: bool, score: str);
    def draw_tint(r: int, g: int, b: int, a: int);
    def draw_powerups(lines: list[str]);
    def end_frame;
    def screenshot(path: str);
    def close;
}

walker RenderPass {
    has targets: list[Area] = [],
        renderer: Renderer = Renderer(),
        drawn: int = 0;

    can start with World entry;
    can draw with Area entry;
}
