import os;

obj ModelAsset {
    has model: AnimatedModel,
        skins: list[Texture];
}

obj AssetLibrary {
    has game: str,
        directory: str = "",
        paks: list[PakArchive] = [],
        pk3: Pk3Assets = Pk3Assets(),
        cache: dict[str, ModelAsset] = {};

    def open(directory: str);

    def exists(name: str) -> bool;
    def loose_path(name: str) -> str;

    def read(name: str) -> bytes;

    def model(name: str, skin: int = 0) -> ModelAsset;

    def close;
}
