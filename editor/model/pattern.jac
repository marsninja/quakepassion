glob SKIN_PATTERNS: list[str] = ["solid", "checks", "stripes", "bars", "dots"];
def pattern_covers(pattern: str, x: int, y: int, grain: int = 4) -> bool;
