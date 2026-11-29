def sound_file(game: str, value: str) -> str;
def model_file(value: str) -> str;
def needed_files(game: str, fields: dict[str, str]) -> list[tuple[str, str]];
def missing_files(needed: list[tuple[str, str]], held: set[str]) -> list[tuple[str, str]];
def held_names(names: list[str]) -> set[str];
def names_file(game: str, fields: dict[str, str], name: str) -> bool;
def file_field(key: str) -> str;
def field_choices(game: str, kind: str, names: list[str]) -> list[str];
def material_spots(material: str) -> list[tuple[str, str]];
