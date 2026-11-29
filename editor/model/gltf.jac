import struct;

obj Json {
    has kind: str = "null",
        text: str = "",
        number: float = 0.0,
        items: list[Json] = [],
        names: list[str] = [];
    def of(name: str) -> Json | None;
    def whole(name: str, otherwise: int = 0) -> int;
    def words(name: str) -> str;
    def listed(name: str) -> list[Json];
}

def:priv past_space(text: str, at: int) -> int;
def:priv json_value(text: str, cursor: list[int], deep: int = 0) -> Json | None;
def json_read(text: str) -> Json | None;
def:priv json_text(words: str) -> str;

def:priv json_number(value: float) -> str;
def base64_bytes(text: str) -> bytes | None;
def:priv facings(mesh: Mesh) -> list[Vec3];
def write_glb(parts: list[tuple[str, Mesh]], name: str = "model") -> bytes;
def:priv accessor_numbers(told: Json, buffers: list[bytes], index: int, each: int) -> list[float];
def read_gltf(data: bytes) -> list[tuple[str, Mesh]] | None;
