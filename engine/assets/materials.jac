obj ModelMaterial {
    has stages: list[ModelStage] = [],
        two_sided: bool = False,
        cull: int = 0,
        unsupported: list[str] = [],
        sky: bool = False,
        farbox: str = "",
        cloud_height: float = 128.0,
        deforms: list[Deform] = [],
        fog: bool = False,
        fog_color: Vec3 = Vec3(),
        fog_depth: float = 1.0,
        portal: bool = False,
        portal_range: float = 256.0;
}

def number_at(tokens: list[str], i: int) -> float;
def wave_at(tokens: list[str], i: int) -> ShaderWave;
def blend_factors(source: str, destination: str) -> str;
def parse_stage_token(tokens: list[str], i: int, stage: ModelStage, material: ModelMaterial) -> int;

def material_name(name: str) -> str;

def model_materials(clean_source: str) -> dict[str, ModelMaterial];
