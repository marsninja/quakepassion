import os;

obj ArchiveMaterials(Materials) {
    has directory: str,
        catalog: AssetCatalog | None = None,
        loader: Loader | None = None,
        found: dict[str, Texture] = {},
        missing: list[str] = [],
        listed: dict[str, list[str]] = {},
        folder: str = "",
        extras: dict[str, str] = {};

    def reader -> Loader;

    def archives -> AssetCatalog | None;
    def open_all;

    def texture(name: str) -> Texture;
    def files_folder -> str;
    def file_names -> list[str];
    def extra_names(key: str) -> list[str];
    def images_under(top: str, lead: str) -> list[str];
    def fetch(name: str) -> Texture | None;
    def has_game(game: str) -> bool;
    def groups -> list[str];
    def names(group: str) -> list[str];

    def close;
}

def small_picture(image: Texture, limit: int = 72) -> Texture;
