def row_starts(text: str, widths: list[int], room: int) -> list[int];
def row_of(starts: list[int], place: int) -> int;
def row_span(text: str, starts: list[int], row: int) -> tuple[int, int];
def row_line(text: str, starts: list[int], row: int) -> int;
def passage_line(text: str) -> str;
def passage_of(line: str) -> str;
def combo_matches(typed: str, choices: list[str]) -> list[str];
def list_first(first: int, lit: int, most: int, count: int) -> int;
