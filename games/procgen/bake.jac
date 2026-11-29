import os;
import time;

glob GENERATOR_VERSION: str = "16";

obj BakeReport {
    has pack: str,
        game: str,
        made: dict[str, int] = {},
        left: dict[str, int] = {},
        files: int = 0,
        seconds: float = 0.0,
        baked: bool = False;

    def words -> str;
}

obj BakeContext {
    has game: str,
        palette: Palette,
        atlas: set[str] = set(),
        slots: dict[str, AssetSlot] = {},
        left_out: list[str] = [];
}

def stem_of(name: str) -> str;
def atlas_skins(manifest: Manifest) -> set[str];
def player_doc(context: BakeContext, slot: AssetSlot) -> ModelDoc | None;
def skin_atlas(name: str, w: int, h: int, game: str) -> Picture;
def toned(paint: Paint, game: str, family: str) -> Paint;
def atlas_indices(name: str, w: int, h: int, context: BakeContext) -> bytes;
def fill(context: BakeContext, slot: AssetSlot) -> list[tuple[str, bytes]];
def stamp_of(path: str, game: str) -> str;

def:priv read_text(path: str) -> str;
def bake_pack(game: str, pack: str, path: str) -> BakeReport;
def packs_of(game: str) -> list[tuple[str, str, str]];
def ensure_generated(game: str) -> list[BakeReport];
