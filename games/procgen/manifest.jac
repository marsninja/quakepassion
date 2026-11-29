import os;
import struct;

node Manifest {
    has game: str,
        pack: str,
        slot_count: int = 0,
        shader_images: dict[str, list[str]] = {};
}

node Source {
    has name: str,
        kind: str = "archive";
}

node AssetSlot {
    has name: str,
        kind: str,
        facts: dict[str, float] = {},
        notes: dict[str, str] = {},
        model: ModelFacts | None = None;

    def fact(key: str, fallback: float = 0.0) -> float;
}

edge Holds: Manifest --> Source {}

edge Wants: Source --> AssetSlot {}

walker CollectSlots {
    has kind: str = "",
        slots: list[AssetSlot] = [],
        seen: set[str] = set();

    can start with Manifest entry;

    can source with Source entry;

    can slot with AssetSlot entry;
}

def slot_kind(name: str, game: str) -> str;

def:priv le16(data: bytes, at: int) -> int;
def wav_facts(data: bytes) -> dict[str, float];
def wav_loudness(data: bytes, body: int, frames: int, per: int, width: int) -> float;
def model_facts(data: bytes, kind: str) -> dict[str, float];
def picture_facts(data: bytes, kind: str, name: str) -> dict[str, float];
def shader_roles(text: str) -> dict[str, str];
def shader_images(text: str) -> dict[str, list[str]];
def q1_map_textures(data: bytes) -> list[tuple[str, int, int]];

obj ManifestBuilder {
    has manifest: Manifest,
        slots: dict[str, AssetSlot] = {};
    def want(source: Source, name: str, kind: str, facts: dict[str, float] = {}) -> AssetSlot;

    def source(name: str, kind: str) -> Source;
}

def:priv wants_facts(kind: str) -> bool;
def build_manifest(game: str, pack: str, path: str) -> Manifest;
def slots_of(manifest: Manifest, kind: str = "") -> list[AssetSlot];
