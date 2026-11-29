obj ShaderStage {
    has lines: list[str] = [],
        line: int = 0;
}

obj ShaderText {
    has name: str,
        lines: list[str] = [],
        stages: list[ShaderStage] = [],
        line: int = 0;
}

obj ShaderFault {
    has line: int,
        words: str,
        shader: str = "";
}

glob SHADER_WORDS: list[str] = [
    "surfaceparm",
    "cull",
    "deformvertexes",
    "tesssize",
    "skyparms",
    "fogparms",
    "nopicmip",
    "nomipmaps",
    "polygonoffset",
    "portal",
    "sort",
    "entitymergable",
    "light",
    "fogonly",
    "cloudparms",
    "lightning",
    "sky",
    "foggen",
    "notc",
];

glob STAGE_WORDS: list[str] = [
    "map",
    "clampmap",
    "animmap",
    "videomap",
    "blendfunc",
    "rgbgen",
    "alphagen",
    "tcgen",
    "texgen",
    "tcmod",
    "depthfunc",
    "depthwrite",
    "alphafunc",
    "detail",
];

glob BLEND_NAMES: list[str] = ["add", "filter", "blend"];

glob BLEND_FACTORS: list[str] = [
    "gl_one",
    "gl_zero",
    "gl_dst_color",
    "gl_one_minus_dst_color",
    "gl_src_alpha",
    "gl_one_minus_src_alpha",
    "gl_dst_alpha",
    "gl_one_minus_dst_alpha",
    "gl_src_color",
    "gl_one_minus_src_color",
    "gl_src_alpha_saturate",
];

glob CHOICES: dict[str, list[str]] = {
    "rgbgen": [
        "identity",
        "identitylighting",
        "vertex",
        "exactvertex",
        "entity",
        "oneminusentity",
        "lightingdiffuse",
        "wave",
        "const",
        "oneminusvertex",
    ],
    "alphagen": [
        "identity",
        "vertex",
        "entity",
        "oneminusentity",
        "lightingspecular",
        "wave",
        "portal",
        "const",
        "oneminusvertex",
    ],
    "tcmod": ["rotate", "scale", "scroll", "stretch", "transform", "turb", "entitytranslate"],
    "tcgen": ["base", "lightmap", "environment", "vector"],
    "texgen": ["base", "lightmap", "environment", "vector"],
    "depthfunc": ["lequal", "equal"],
    "alphafunc": ["gt0", "lt128", "ge128"],
    "cull": ["front", "back", "none", "disable", "twosided"],
};
def:priv bare(line: str) -> str;
def read_shaders(text: str) -> tuple[list[ShaderText], list[ShaderFault]];
def write_shaders(shaders: list[ShaderText]) -> str;
def directive(lines: list[str], key: str) -> str;
def with_directive(lines: list[str], key: str, value: str, also: str = "") -> list[str];

def shader_named(shaders: list[ShaderText], name: str) -> ShaderText | None;
def line_fault(line: str, staged: bool) -> str;
def shader_faults(shader: ShaderText) -> list[ShaderFault];
