import os;

import from vendor.raylib {
    def DrawLine3D(startPos: Vector3, endPos: Vector3, color: Color) -> None;
    def DrawRectangle(x: i32, y: i32, width: i32, height: i32, color: Color) -> None;
    def SetTargetFPS(fps: i32) -> None;
    def SetExitKey(key: i32) -> None;
    def rlSetClipPlanes(nearPlane: f64, farPlane: f64) -> None;

    obj Color {
        has r: u8,
            g: u8,
            b: u8,
            a: u8;
    }

    obj Vector3 {
        has x: f32,
            y: f32,
            z: f32;
    }

    obj Camera3D {
        has position: Vector3,
            target: Vector3,
            up: Vector3,
            fovy: f32,
            projection: i32;
    }

    def InitWindow(width: i32, height: i32, title: str) -> None;
    def IsWindowReady -> bool;
    def WindowShouldClose -> bool;
    def CloseWindow -> None;
    def BeginDrawing -> None;
    def EndDrawing -> None;
    def GetFrameTime -> f32;
    def TakeScreenshot(fileName: str) -> None;
    def DrawFPS(posX: i32, posY: i32) -> None;
    def ClearBackground(color: Color) -> None;
    def BeginMode3D(camera: Camera3D) -> None;
    def EndMode3D -> None;
    def BeginScissorMode(x: i32, y: i32, width: i32, height: i32) -> None;
    def EndScissorMode -> None;
    def DrawCube(position: Vector3, width: f32, height: f32, length: f32, color: Color) -> None;
    def DrawCubeWires(
        position: Vector3, width: f32, height: f32, length: f32, color: Color
    ) -> None;
    def DrawText(text: str, posX: i32, posY: i32, fontSize: i32, color: Color) -> None;
    obj rlVertexBuffer;
    obj rlDrawCall;

    obj rlRenderBatch {
        has bufferCount: i32,
            currentBuffer: i32,
            vertexBuffer: ptr[rlVertexBuffer],
            draws: ptr[rlDrawCall],
            drawCounter: i32,
            currentDepth: f32;
    }

    obj BatchShader {
        has id: u32,
            locs: u64;
    }

    def LoadShaderFromMemory(vs: str, fs: str) -> BatchShader;
    def UnloadShader(shader: BatchShader) -> None;
    def BeginShaderMode(shader: BatchShader) -> None;
    def EndShaderMode -> None;
    def rlLoadRenderBatch(numBuffers: i32, bufferElements: i32) -> rlRenderBatch;
    def rlUnloadRenderBatch(batch: rlRenderBatch) -> None;
    def rlSetRenderBatchActive(batch: &mut Pinned[rlRenderBatch] | None) -> None;
    def SetConfigFlags(flags: u32) -> None;
    def IsWindowResized -> bool;

    obj Vector2 {
        has x: f32,
            y: f32;
    }

    def SetWindowState(flags: u32) -> None;
    def ClearWindowState(flags: u32) -> None;
    def SetWindowPosition(x: i32, y: i32) -> None;
    def GetMonitorPosition(monitor: i32) -> Vector2;
    def GetScreenWidth -> i32;
    def GetScreenHeight -> i32;
    def SetWindowSize(width: i32, height: i32) -> None;
    def SetWindowMinSize(width: i32, height: i32) -> None;
    def GetCurrentMonitor -> i32;
    def GetTime -> f64;
    def WaitTime(seconds: f64) -> None;
    def GetMonitorWidth(monitor: i32) -> i32;
    def GetMonitorHeight(monitor: i32) -> i32;
    def GetRenderWidth -> i32;
    def GetRenderHeight -> i32;

    obj ScreenImage {
        has data: u64,
            width: i32,
            height: i32,
            mipmaps: i32,
            format: i32;
    }

    def rlViewport(x: i32, y: i32, width: i32, height: i32) -> None;
    def rlSetMatrixProjection(proj: Matrix) -> None;
    def rlDrawRenderBatchActive -> None;
    def rlEnableWireMode -> None;
    def rlDisableWireMode -> None;
    def rlReadScreenPixels(width: i32, height: i32) -> u64;
    def ExportImage(image: ScreenImage, fileName: str) -> bool;
    def MemFree(ptr: u64) -> None;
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
