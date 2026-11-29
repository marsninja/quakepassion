obj Project {
    has name: str = "",
        game: str = "passion",
        start: str = "",
        scenes: list[str] = [],
        material: str = "",
        build: str = "",
        bake: int = 0,
        addons: list[str] = [],
        recipes: dict[str, str] = {},
        links: dict[str, str] = {},
        lists: dict[str, list[str]] = {},
        other: list[str] = [];
}

glob MANIFEST_NAME: str = "project.qp";
def manifest_words(line: str) -> list[str];
def manifest_word(word: str) -> str;
def file_name(words: str) -> str;

def read_project(text: str) -> Project;

def write_project(project: Project) -> str;
def addon_classes(text: str) -> list[str];
def addon_folders(text: str) -> dict[str, str];
def addon_label(path: str) -> str;
