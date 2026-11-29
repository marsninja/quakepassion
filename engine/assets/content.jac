import os;

glob PATH_SEPARATOR: str = ";";

edge Stocks: Shelf --> ContentPack {}

edge Over: ContentPack --> ContentPack {}

node ContentPack {
    has id: str,
        game: str,
        title: str,
        folder: str,
        order: int = 0;
}

walker Layers {
    has packs: list[ContentPack] = [];

    can climb with ContentPack entry;
}

walker FindPack {
    has id: str,
        found: ContentPack | None = None;

    can start with Shelf entry;

    can check with ContentPack entry;
}

walker GamePacks {
    has game: str,
        packs: list[ContentPack] = [];

    can start with Shelf entry;

    can check with ContentPack entry;
}

node Shelf {
    has stocked: int = 0;
    def stock(id: str, game: str, title: str, folder: str, base: str = "") -> ContentPack;

    def find(id: str) -> ContentPack | None;
    def packs(game: str) -> list[ContentPack];
}

obj ContentState {
    has shelf: Shelf | None = None,
        playing: dict[str, str] = {},
        folders: dict[str, str] = {},
        folders_read: bool = False;
}

glob _content: ContentState = ContentState();
def shelf -> Shelf;
def folders_path -> str;
def read_folders(text: str) -> dict[str, str];
def folders_text(folders: dict[str, str]) -> str;
def set_folders -> dict[str, str];
def keep_folder(id: str, folder: str) -> bool;
def assets_root -> str;
def pack_folder(pack: ContentPack) -> str;
def installed(pack: ContentPack) -> bool;
def pack_path(pack: ContentPack) -> str;
def game_packs(game: str) -> list[ContentPack];
def playing(game: str) -> ContentPack | None;
def play_pack(id: str) -> str;
def pack_start_map(id: str) -> str;
def game_directory(game: str) -> str;
def search_folders(path: str) -> list[str];
def archive_paths(path: str, extension: str) -> list[str];
def loose_file(path: str, name: str) -> str;
