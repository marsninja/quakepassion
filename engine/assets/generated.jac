import os;

obj GeneratedState {
    has on: bool = False;
}

glob _generated: GeneratedState = GeneratedState();

def generated_on -> bool;

def set_generated(on: bool);
def generated_root -> str;
def generated_folder(pack_id: str) -> str;
def generated_archive_name(game: str) -> str;
def with_generated(path: str, pack_id: str) -> str;
def is_generated_folder(folder: str) -> bool;
def miptex_path(name: str) -> str;
def generated_miptex(textures: list[Texture], paks: list[PakArchive]) -> list[Texture];
