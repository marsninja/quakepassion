import os;
import from zipfile { ZipFile }

obj Pk3Assets {
    has archives: list[ZipFile] = [],
        owners: dict[str, int] = {},
        canonical_names: dict[str, str] = {},
        shaders: dict[str, str] = {},
        alpha_tests: dict[str, int] = {},
        additive: dict[str, bool] = {},
        two_sided: dict[str, bool] = {},
        model_shaders: dict[str, ModelMaterial] = {},
        trace: str = "";

    def open(directory: str);

    def exists(name: str) -> bool;

    def read(name: str) -> bytes;

    def image_name(name: str) -> str;

    def parse_shaders(source: str);

    def texture(texture: Texture);
    def model_stages(name: str) -> list[ModelStage];
    def model_blockers(name: str) -> list[str];
    def model_hidden(name: str) -> bool;
    def surface_stages(name: str) -> list[ModelStage];
    def portal_range(name: str) -> float;
    def fog_parms(name: str) -> list[float];
    def is_sky(name: str) -> bool;
    def sky_parts(name: str) -> SkyParts;
    def surface_deforms(name: str) -> list[Deform];

    def model_image(name: str, two_sided: bool) -> Texture;

    def close;
}

obj SkyParts {
    has farbox: list[Texture] = [],
        cloud_height: float = 128.0,
        clouds: list[ModelStage] = [];
}

def file_key(name: str) -> str;
def white_texture -> Texture;
def default_texture -> Texture;

def image_extension(path: str) -> str;
def layered_material(material: ModelMaterial) -> bool;
