def resident_megabytes(said: str) -> float;
def memory_words(megabytes: float) -> str;
def flash_level(now: float, last: float, span: float = 1.0) -> float;
def graph_places(places: list[list[int]], wide: int, tall: int, gap: int) -> list[list[int]];

glob JOURNAL_MARK: str = "//@step ";

def journal_text(steps: list[tuple[str, str]]) -> str;
def read_journal(text: str) -> list[tuple[str, str]];
