obj LeakReport {
    has sealed: bool = True,
        path: list[Vec3] = [],
        cells: int = 0,
        gave_up: bool = False;
}

def find_leak(
    brushes: list[list[Side]], starts: list[Vec3], cell: float = 16.0, budget: int = 300000
) -> LeakReport;
