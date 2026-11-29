import math;

obj AnimationGroup {
    has first: int,
        count: int,
        intervals: list[float] = [];
}

obj ModelTag {
    has name: str,
        origin: Vec3,
        axes: list[Vec3];
}

obj TagFrame {
    has tags: list[ModelTag] = [];
}

obj AnimationFrame {
    has name: str = "",
        vertices: list[Vec3] = [],
        normals: list[Vec3] = [],
        normal_indices: bytes = b"";
}

def frame_normals(frame: AnimationFrame) -> list[Vec3];

obj ShaderWave {
    has func: str = "sin",
        base: float = 0.0,
        amplitude: float = 0.0,
        phase: float = 0.0,
        frequency: float = 0.0;

    def at(seconds: float) -> float;
    def shifted(seconds: float, offset: float) -> float;
}

obj TexMod {
    has kind: str,
        a: float = 0.0,
        b: float = 0.0,
        wave: ShaderWave = ShaderWave(),
        matrix: list[float] = [];
}

obj Deform {
    has kind: str,
        spread: float = 0.0,
        wave: ShaderWave = ShaderWave(),
        vector: Vec3 = Vec3(),
        width: float = 0.0,
        height: float = 0.0,
        speed: float = 0.0;
}

glob SHADER_CULL_FRONT: int = 0,
     SHADER_CULL_BACK: int = 1,
     SHADER_CULL_NONE: int = 2;

obj ModelStage {
    has texture: Texture = Texture(),
        frames: list[Texture] = [],
        frequency: float = 0.0,
        environment: bool = False,
        blend: str = "opaque",
        lightmap: bool = False,
        white: bool = False,
        blend_source: str = "",
        blend_destination: str = "",
        rgb: str = "identity",
        rgb_wave: ShaderWave = ShaderWave(),
        rgb_const: list[float] = [1.0, 1.0, 1.0],
        alpha: str = "identity",
        alpha_wave: ShaderWave = ShaderWave(),
        alpha_const: float = 1.0,
        mods: list[TexMod] = [],
        alpha_test: int = 0,
        depth_write: bool = False,
        depth_equal: bool = False,
        vectors: list[Vec3] = [],
        clamp: bool = False,
        cull: int = 0,
        deforms: list[Deform] = [];
}

def stage_frame(seconds: float, frequency: float, count: int) -> int;

obj AnimatedSurface {
    has name: str = "",
        frames: list[AnimationFrame] = [],
        indices: list[int] = [],
        uv: list[float] = [],
        skins: list[str] = [],
        embedded_skins: list[Texture] = [],
        frame_groups: list[AnimationGroup] = [],
        skin_groups: list[AnimationGroup] = [],
        stages: list[ModelStage] = [];
}

obj AnimatedModel {
    has surfaces: list[AnimatedSurface] = [],
        tags: list[TagFrame] = [],
        flags: int = 0,
        baked_light: bool = False;
}

def model_name(data: bytes, offset: int, size: int) -> str;

def model_count(value: int, maximum: int, label: str, minimum: int = 1) -> int;
def pose(surface: AnimatedSurface, first: int, second: int, blend: float) -> list[Vec3];
