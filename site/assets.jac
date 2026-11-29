import os;

glob GAME_FOLDERS: dict[str, list[str]] = {"q1": ["id1"], "q2": ["baseq2"], "q3": ["baseq3"]};

def assets_root -> str;
def:pub game_files(game: str) -> list[str];
def:pub game_file(path: str) -> File;
