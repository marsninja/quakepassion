glob ASK_KINDS: list[str] = ["set", "fire", "pick", "say", "add"];
def json_word(text: str) -> str;
def scene_json(
    name: str,
    game: str,
    event: str,
    words: list[str],
    on: int,
    entities: list[tuple[int, dict[str, str]]],
) -> str;
def launcher_text(module: str, named: str, source: str, result: str) -> str;
def asked_words(line: str) -> list[str];
def read_asked(text: str) -> list[list[str]];
def script_walkers(source: str) -> list[str];
def script_classes(source: str) -> list[str];
def said_faults(said: str, file_name: str) -> list[tuple[int, str]];
def starter_script(named: str) -> str;
def library_text -> str;
