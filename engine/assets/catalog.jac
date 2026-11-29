obj AssetCatalog {
    has game: str,
        directory: str,
        libraries: dict[str, AssetLibrary] = {};
    def source(game: str) -> AssetLibrary;
    def model(reference: str, skin: int = 0) -> ModelAsset;
    def close;
}
