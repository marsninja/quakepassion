obj Search {
    has words: list[str] = [],
        kind: str = "",
        game: str = "",
        tag: str = "",
        size: str = "";
    def idle -> bool;
}

glob KIND_WORDS: dict[str, str] = {
    "image": "image",
    "images": "image",
    "texture": "image",
    "textures": "image",
    "picture": "image",
    "text": "text",
    "script": "text",
    "scripts": "text",
    "sound": "sound",
    "sounds": "sound",
    "model": "model",
    "models": "model",
    "map": "map",
    "maps": "map",
    "level": "map",
    "levels": "map",
    "other": "other",
};

glob GAME_WORDS: dict[str, str] = {
    "q1": "q1",
    "quake": "q1",
    "quake1": "q1",
    "q2": "q2",
    "quake2": "q2",
    "q3": "q3",
    "quake3": "q3",
    "arena": "q3",
};
def search_of(text: str) -> Search;
def name_found(asked: Search, game: str, name: str, tags: list[str] = []) -> bool;

def:priv whole(words: str) -> int;
def size_fits(rule: str, wide: int, tall: int) -> bool;
def tags_from(text: str) -> dict[str, list[str]];
def tags_text(tags: dict[str, list[str]]) -> str;
def tags_with(
    tags: dict[str, list[str]], key: str, word: str, on: bool = True
) -> dict[str, list[str]];
def colours_used(rgba: bytes, most: int = 4096) -> tuple[int, int];
