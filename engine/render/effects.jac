import math;
import struct;

import from vendor.raylib {
    def rlTextureParameters(id: u32, param: i32, value: i32) -> None;
    def rlLoadTexture(data: bytes, width: i32, height: i32, format: i32, mipmapCount: i32) -> u32;
    def rlUnloadTexture(id: u32) -> None;
    def rlGetTextureIdDefault -> u32;
    def rlDrawRenderBatchActive -> None;
    def BeginBlendMode(mode: i32) -> None;
    def EndBlendMode -> None;
    def rlSetBlendFactors(src: i32, dst: i32, equation: i32) -> None;
    def rlDisableDepthMask -> None;
    def rlEnableDepthMask -> None;
    def rlDisableDepthTest -> None;
    def rlEnableDepthTest -> None;
    def rlDisableBackfaceCulling -> None;
    def rlEnableBackfaceCulling -> None;
    def rlEnableVertexBuffer(id: u32) -> None;
    def rlSetVertexAttribute(
        index: u32, compSize: i32, kind: i32, normalized: bool, stride: i32, offset: i32
    ) -> None;
    def rlUnloadVertexBuffer(vboId: u32) -> None;
}

glob EFFECT_STRIDE: int = 76;

glob EFFECT_VS: str = """#version 330
in vec2 corner;
in vec3 center;
in vec3 axisU;
in vec3 axisV;
in vec4 extent;
in vec4 texRect;
in vec4 tint;
in float spin;
uniform mat4 mvp;
uniform vec4 side;
uniform vec4 up;
out vec2 uv;
out vec4 shade;
void main() {
    vec3 across = dot(axisU, axisU) > 0.0 ? axisU : side.xyz;
    vec3 along = dot(axisV, axisV) > 0.0 ? axisV : up.xyz;
    vec2 at = mix(extent.xy, extent.zw, corner);
    vec2 t = mix(texRect.xy, texRect.zw, corner) - 0.5;
    float c = cos(spin);
    float s = sin(spin);
    uv = vec2(0.5 + t.x * c - t.y * s, 0.5 + t.x * s + t.y * c);
    shade = tint;
    gl_Position = mvp * vec4(center + across * at.x + along * at.y, 1.0);
}
""",
     EFFECT_FS: str = """#version 330
in vec2 uv;
in vec4 shade;
uniform sampler2D art;
out vec4 finalColor;
void main() {
    finalColor = texture(art, uv) * shade;
}
""";

glob EFFECT_RINGS: int = 16,
     EFFECT_FIRST_CAPACITY: int = 1024;

glob EFFECT_BLEND_ALPHA: int = 0,
     EFFECT_BLEND_ADD: int = 1,
     EFFECT_BLEND_DARKEN: int = 2;
def view_cone(eye: Vec3, forward: Vec3) -> ShadowSight;
def sight_cone(eye: Vec3, forward: Vec3, tan_x: float, tan_y: float) -> ShadowSight;
def effect_byte(value: float) -> int;

obj SpriteRun {
    has texture: int,
        blend: int,
        first: int,
        count: int = 0;
}

obj EffectQuads {
    has program: GpuProgram = GpuProgram(),
        rings: list[GpuMesh] = [],
        capacities: list[int] = [],
        layout: list[VertexAttribute] = [],
        corner_location: int = -1,
        turn: int = 0,
        packed: bytearray = bytearray(),
        count: int = 0,
        runs: list[SpriteRun] = [],
        white: int = 0,
        side: Vec3 = Vec3(),
        up: Vec3 = Vec3();

    def open;
    def add(
        texture: int,
        blend: int,
        center: Vec3,
        across: Vec3,
        along: Vec3,
        x0: float,
        y0: float,
        x1: float,
        y1: float,
        u0: float,
        v0: float,
        u1: float,
        v1: float,
        red: int,
        green: int,
        blue: int,
        alpha: int,
        spin: float = 0.0,
    );
    def ring(count: int) -> GpuMesh;
    def point(mesh: GpuMesh, first: int);
    def flush(depth_write: bool = False, depth_test: bool = True);

    def close;
}

glob BALLOON_SHADER: str = "sprites/balloon3",
     AWARD_SHADERS: dict[str, str] = {
         "impressive": "medal_impressive",
         "excellent": "medal_excellent",
         "gauntlet": "medal_gauntlet",
     };

obj Awarded {
    has actor: Opponent,
        award: str;
}

walker GatherEffects {
    has marks: list[ImpactMark] = [],
        trails: list[ShotTrail] = [],
        blasts: list[Explosion] = [],
        projectiles: list[Projectile] = [],
        field: ParticleField | None = None,
        balloons: bool = False,
        talkers: list[Opponent] = [],
        awarded: list[Awarded] = [];

    can begin with World entry;
    can honour with ArenaMatch entry;
    can talker with Opponent entry;

    can particles with ParticleField entry;

    can mark with ImpactMark entry;

    can trail with ShotTrail entry;

    can blast with Explosion entry;

    can projectile with Projectile entry;
}

obj UploadedSprite {
    has frame: SpriteFrame,
        texture: int,
        additive: bool = False,
        rotate: float = 0.0;
}

obj ShaderSprite {
    has source: ModelStage,
        frames: list[int] = [];
}

glob STYLED_TRAILS: list[str] = [
    "rail",
    "q3_rail",
    "lightning",
    "player_lightning",
    "q1_lightning3",
    "drain",
    "laser_red",
    "laser_green",
    "laser_blue",
    "laser_yellow",
    "laser_orange",
];

glob QUAKE2_LASER_COLORS: dict[str, list[int]] = {
    "laser_red": [240, 240, 242, 242],
    "laser_green": [211, 210, 209, 208],
    "laser_blue": [241, 241, 243, 243],
    "laser_yellow": [223, 222, 221, 220],
    "laser_orange": [227, 226, 225, 224],
};

obj EffectCvars {
    has old_rail: Cvar = Cvar(
            name="cg_oldRail",
            reset_text="1",
            kind="bool",
            flags=CVAR_ARCHIVE,
            description="draw the railgun's core only, without the spiral of rings",
        ),
        rail_time: Cvar = Cvar(
            name="cg_railTrailTime",
            reset_text="400",
            kind="float",
            low=0.0,
            high=10000.0,
            flags=CVAR_ARCHIVE,
            description="milliseconds a railgun's core takes to fade",
        ),
        shadows: Cvar = Cvar(
            name="cg_shadows",
            reset_text="1",
            kind="int",
            low=0.0,
            high=3.0,
            flags=CVAR_ARCHIVE,
            description="player shadows: 0 none, 1 a blob on the ground (2 and 3, the original's "
                "stencil and projection shadows, draw none)",
        );
}

glob RAIL_SPIRAL_RADIUS: float = 4.0,
     RAIL_SPIRAL_SPACING: int = 5,
     RAIL_SPIRAL_START: float = 20.0,
     RAIL_SPIRAL_FIRST_AXIS: int = 18,
     RAIL_RING_RADIUS: float = 1.1,
     RAIL_RING_DRIFT: float = 6.0,
     RAIL_RING_LIFE: float = 0.6;

glob RAIL_RING_SPIN: float = -30.0;

obj RailRing {
    has pos: Vec3,
        age: float;
}

def rail_core_ends(start: Vec3, finish: Vec3, old_rail: bool) -> list[Vec3];
def rail_rings(start: Vec3, finish: Vec3, age: float) -> list[RailRing];

obj EffectScene {
    has cvars: EffectCvars = EffectCvars(),
        shadow_source: CollisionMap | None = None,
        shadow_view: CollisionMap | None = None,
        shadow_cuts: list[ShadowCut] = [],
        flight: dict[str, list[UploadedSprite]] = {},
        burst: dict[str, list[UploadedSprite]] = {},
        textures: list[int] = [],
        models: dict[str, ModelRenderer] = {},
        renderers: dict[str, ModelRenderer] = {},
        rules: dict[str, EffectRule] = {},
        blast_frames: dict[str, list[UploadedSprite]] = {},
        blast_models: dict[str, list[ModelRenderer]] = {},
        blast_shaders: dict[str, ModelRenderer] = {},
        blast_stages: dict[str, list[ShaderSprite]] = {},
        quads: EffectQuads = EffectQuads(),
        polygons: ScenePolygons = ScenePolygons(),
        particles: ParticleRing = ParticleRing(),
        palette: bytes = b"",
        lighting: Lighting = Lighting(),
        game: str = "";
    def declare(shell: Shell);

    def keys -> list[str];

    def frames(library: AssetLibrary, path: str, rule: EffectRule) -> list[UploadedSprite];

    def upload(game: str, directory: str, rules: list[EffectRule]);
    def upload_shader_blast(library: AssetLibrary, rule: EffectRule, model_path: bool);
    def billboard(
        sprite: UploadedSprite,
        center: Vec3,
        blend: int,
        scale: float = 1.0,
        shade: float = 1.0,
        alpha: float = 1.0,
        angle: float = 0.0,
        tint: Vec3 = Vec3(x=1.0, y=1.0, z=1.0),
    );

    def draw(
        world: World,
        eye: Vec3,
        yaw: float,
        pitch: float,
        lighting: Lighting = Lighting(),
        blend: TickBlend = TickBlend(),
        collision: CollisionMap | None = None,
        player: Player | None = None,
    );
    def draw_bfg_lasers(projectiles: list[Projectile], blend: TickBlend);
    def draw_particles(world: World, yaw: float, pitch: float, blend: TickBlend = TickBlend());
    def add_balloons(talkers: list[Opponent], blend: TickBlend) -> bool;
    def add_awards(awarded: list[Awarded], blend: TickBlend) -> bool;
    def float_sprite(actor: Opponent, sprite: UploadedSprite, blend: TickBlend);
    def shadow_marks(
        world: World,
        collision: CollisionMap | None,
        player: Player | None,
        blend: TickBlend,
        sight: ShadowSight | None = None,
    ) -> list[ImpactMark];
    def draw_puffs(field: ParticleField, eye: Vec3);
    def draw_blasts(blasts: list[Explosion], eye: Vec3);
    def shader_sprite(stages: list[ShaderSprite], rule: EffectRule, blast: Explosion);
    def draw_marks(marks: list[ImpactMark], eye: Vec3);
    def beam_quad(
        texture: int,
        blend: int,
        start: Vec3,
        finish: Vec3,
        across: Vec3,
        width: float,
        color: Vec3,
        u0: float = 0.0,
        u1: float = 1.0,
        v0: float = 0.0,
        v1: float = 1.0,
        alpha: float = 1.0,
    );
    def beam_side(start: Vec3, finish: Vec3, eye: Vec3) -> Vec3;
    def draw_trails(all_trails: list[ShotTrail], eye: Vec3, now: float);
    def rail_core(start: Vec3, finish: Vec3, eye: Vec3, age: float);
    def rail_spiral(start: Vec3, finish: Vec3, age: float);
    def lightning_bolt(start: Vec3, finish: Vec3, eye: Vec3, now: float);
    def laser_beam(start: Vec3, finish: Vec3, colors: list[int], diameter: float, age: float);
    def palette_color(index: int) -> Vec3;
    def draw_segments(
        key: str, start: Vec3, finish: Vec3, eye: Vec3, age: float, step: float, even: bool
    );

    def close;
}
