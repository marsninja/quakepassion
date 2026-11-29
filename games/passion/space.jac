node Space {
    has id: int,
        role: str = "room",
        kind: str = "traced",
        district: int = 0,
        x: int = 0,
        y: int = 0,
        z: int = 0,
        w: int = 8,
        d: int = 8,
        h: int = 10,
        tension: float = 0.0,
        sky: bool = False,
        variant: int = 0,
        flood: int = 0,
        deadly: bool = False,
        levels: list[int] = [],
        stage: list[int] = [],
        kept: list[list[int]] = [];

    def middle_x -> float;

    def middle_y -> float;
}
