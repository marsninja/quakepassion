obj Place {
    has entity: int,
        brush: int = -1,
        words: str = "";
}

def recipe_steps(words: str) -> list[str];
def step_line(template: str, map_path: str) -> str;
def number_after(line: str, word: str) -> int;
def place_of_line(map_text: str, number: int) -> Place | None;
def places_named(text: str, map_text: str = "") -> list[Place];
def text_mark(text: str) -> str;
