import math;
import struct;
def turned_about(corners: list[int]) -> list[int];
def doc_from_model(model: AnimatedModel, name: str = "model") -> ModelDoc;
def point_normals(mesh: Mesh) -> list[Vec3];
def model_of(doc: ModelDoc) -> AnimatedModel;
def:priv name_bytes(name: str, size: int) -> bytes;

def:priv vector_bytes(vector: Vec3) -> bytes;
def md3_limits(doc: ModelDoc) -> list[str];
def write_md3(doc: ModelDoc) -> bytes;
def md2_limits(doc: ModelDoc) -> list[str];
def:priv nearest_normal(facing: Vec3) -> int;
def write_md2(doc: ModelDoc, wide: int = 256, tall: int = 256) -> bytes;
def mdl_limits(doc: ModelDoc) -> list[str];
def grey_palette -> bytes;
def palette_indices(texels: bytes, palette: bytes) -> bytes;
def write_mdl(doc: ModelDoc, wide: int = 128, tall: int = 128, skin: bytes = b"") -> bytes;
