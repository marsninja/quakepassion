import struct;

import from vendor.raylib {
    def rlLoadTexture(data: bytes, width: i32, height: i32, format: i32, mipmapCount: i32) -> u32;
    def rlUnloadTexture(id: u32) -> None;
    def rlTextureParameters(id: u32, param: i32, value: i32) -> None;
    def rlDrawRenderBatchActive -> None;
    def BeginBlendMode(mode: i32) -> None;
    def EndBlendMode -> None;
    def rlDisableDepthMask -> None;
    def rlEnableDepthMask -> None;
    def rlDisableBackfaceCulling -> None;
    def rlEnableBackfaceCulling -> None;
}

glob PARTICLE_STRIDE: int = 64;

glob PARTICLE_VS: str = """#version 330
in vec2 corner;
in vec3 origin;
in vec3 velocity;
in vec3 accel;
in vec4 timing;
in vec3 look;
uniform mat4 mvp;
uniform float now;
uniform vec3 side;
uniform vec3 up;
uniform sampler2D palette;
uniform vec4 ramps[6];
out vec2 spot;
out vec4 shade;
flat out float rounded;
float ramp(int table, float at) {
    int i = table * 8 + int(at);
    return ramps[i / 4][i - (i / 4) * 4];
}
void main() {
    gl_Position = vec4(0.0, 0.0, -2.0, 1.0);
    spot = corner;
    shade = vec4(0.0);
    rounded = 0.0;
    float t = now - timing.x;
    int kind = int(timing.w + 0.5);
    if (t < 0.0 || t > timing.y) return;
    const float g = 40.0;
    vec3 p = origin + velocity * t;
    float index = look.x;
    float alpha = 1.0;
    if (kind == 1 || kind == 2) {
        p.z -= 0.5 * g * t * t;
    } else if (kind == 3) {
        p.z += 0.5 * g * t * t;
        float r = timing.z + 5.0 * t;
        if (r >= 6.0) return;
        index = ramp(2, r);
    } else if (kind == 4 || kind == 6) {
        float e = (exp(4.0 * t) - 1.0) / 4.0;
        p = origin + velocity * e;
        p.z += g / 4.0 * (t - e);
        if (kind == 4) {
            float r = timing.z + 10.0 * t;
            if (r >= 8.0) return;
            index = ramp(0, r);
        }
    } else if (kind == 5) {
        float s = 1.0 - exp(-t);
        p = origin + velocity * s;
        p.z += g * (s - t);
        float r = timing.z + 15.0 * t;
        if (r >= 8.0) return;
        index = ramp(1, r);
    } else if (kind == 7) {
        float s = (1.0 - exp(-4.0 * t)) / 4.0;
        p = vec3(origin.xy + velocity.xy * s, origin.z + velocity.z * t - 0.5 * g * t * t);
    } else if (kind >= 8) {
        p += accel * (t * t);
        alpha = look.y + look.z * t;
        if (alpha <= 0.0) return;
        alpha = min(alpha, 1.0);
    }
    vec3 color;
    if (kind == 9 || kind == 10) {
        color = vec3(floor(index / 65536.0), mod(floor(index / 256.0), 256.0), mod(index, 256.0)) / 255.0;
    } else {
        color = texelFetch(palette, ivec2(int(index + 0.5), 0), 0).rgb;
    }
    float depth = (mvp * vec4(p, 1.0)).w;
    vec3 at;
    if (kind == 8 || kind == 10) {
        float size = (kind == 10 ? 4.0 : 1.5) * (depth < 20.0 ? 1.0 : 1.0 + depth * 0.004);
        at = p + (side * corner.x + up * corner.y) * size;
        rounded = 1.0;
    } else {
        float size = kind == 9 ? 1.2 : min(max(1.6, depth / 160.0), depth / 40.0);
        at = p + (side * (corner.x - 0.5) + up * (corner.y - 0.5)) * size;
    }
    shade = vec4(color, alpha);
    gl_Position = mvp * vec4(at, 1.0);
}
""",
     PARTICLE_FS: str = """#version 330
in vec2 spot;
in vec4 shade;
flat in float rounded;
out vec4 finalColor;
void main() {
    if (rounded > 0.5) {
        ivec2 texel = ivec2(spot * 8.0);
        bool edge = texel.x == 0 || texel.x == 3;
        if (texel.x > 3 || texel.y > 3 || (edge && (texel.y == 0 || texel.y == 3))) discard;
    }
    finalColor = shade;
}
""";
def pack_particle(out: bytearray, offset: int, particle: Particle);

obj ParticleRing {
    has program: GpuProgram = GpuProgram(),
        mesh: GpuMesh = GpuMesh(),
        palette: int = 0,
        cursor: int = 0,
        filled: int = 0,
        depth_write: bool = False;
    def open(palette: bytes, depth_write: bool);
    def feed(field: ParticleField);
    def draw(now: float, yaw: float, pitch: float);

    def close;
}
