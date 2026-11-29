import os;
def own_files(folder: str) -> list[str];
def texture_rgba(image: Texture) -> bytes;

obj AssetReel {
    has frames: list[Texture] = [],
        film: Film | None = None,
        total: int = 0,
        index: int = 0,
        rate: int = 10,
        ended: bool = False,
        heard: bytes = b"",
        heard_rate: int = 0,
        heard_width: int = 0,
        heard_channels: int = 0;
}

def film_picture(film: Film, name: str, reel: AssetReel | None = None) -> Texture | None;
def reel_next(reel: AssetReel, name: str = "") -> Texture | None;
def reel_before(reel: AssetReel) -> Texture | None;

obj AssetLook {
    has game: str = "",
        name: str = "",
        kind: str = "other",
        size: int = 0,
        note: str = "",
        image: Texture | None = None,
        lines: list[str] = [],
        material: str = "",
        reel: AssetReel | None = None;
}

obj AssetIndex {
    has shelf: ArchiveMaterials,
        listed: dict[str, list[str]] = {},
        home: str = "";
    def games -> list[str];
    def names(game: str) -> list[str];

    def children(game: str, folder: str) -> tuple[list[str], list[str]];
    def read(game: str, name: str) -> bytes | None;
    def lump_image(game: str, name: str) -> Texture | None;
    def sprite_reel(game: str, name: str, data: bytes) -> AssetReel | None;
    def look(game: str, name: str, most: int = 200) -> AssetLook;
}
