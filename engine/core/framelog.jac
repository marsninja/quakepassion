glob FRAME_COLUMNS: list[str] = [
    "at",
    "frame",
    "ticks",
    "dt",
    "before",
    "sim",
    "visible",
    "portal",
    "world",
    "models",
    "effects",
    "weapon",
    "hud",
    "present",
];

obj FrameLog {
    has path: str = "",
        limit: float = 0.0,
        first: float = 0.0,
        last: float = 0.0,
        rows: list[float] = [];
    def note(now: float, ticks: int, dt: float, times: list[float]) -> bool;

    def save;
}
