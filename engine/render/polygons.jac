import struct;

import from vendor.raylib {
    def rlGetTextureIdDefault -> u32;
    def rlDrawRenderBatchActive -> None;
    def BeginBlendMode(mode: i32) -> None;
    def EndBlendMode -> None;
    def rlSetBlendFactors(src: i32, dst: i32, equation: i32) -> None;
    def rlDisableDepthMask -> None;
    def rlEnableDepthMask -> None;
    def rlDisableBackfaceCulling -> None;
    def rlEnableBackfaceCulling -> None;
}

glob POLYGON_STRIDE: int = 24;

glob POLYGON_BLEND_ALPHA: int = 0,
     POLYGON_BLEND_ADD: int = 1,
     POLYGON_BLEND_DARKEN: int = 2;

glob POLYGON_VS: str = """#version 330
in vec3 position;
in vec2 texcoord;
in vec4 color;
uniform mat4 mvp;
out vec2 uv;
out vec4 shade;
void main() {
    uv = texcoord;
    shade = color;
    gl_Position = mvp * vec4(position, 1.0);
}
""",
     POLYGON_FS: str = """#version 330
in vec2 uv;
in vec4 shade;
uniform sampler2D art;
out vec4 finalColor;
void main() {
    finalColor = texture(art, uv) * shade;
}
""";

obj PolygonRun {
    has texture: int,
        blend: int,
        first: int,
        count: int = 0;
}

obj ScenePolygons {
    has program: GpuProgram = GpuProgram(),
        mesh: GpuMesh = GpuMesh(),
        capacity: int = 0,
        packed: bytearray = bytearray(),
        count: int = 0,
        runs: list[PolygonRun] = [],
        white: int = 0,
        layout: list[VertexAttribute] = [];

    def open;
    def add(
        texture: int,
        blend: int,
        points: list[Vec3],
        st: list[float],
        red: int,
        green: int,
        blue: int,
        alpha: int,
    );
    def flush;

    def close;
}
