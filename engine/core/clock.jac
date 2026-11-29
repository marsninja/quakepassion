obj Clock {
    has tick_rate: float = 0.05,
        max_ticks_per_frame: int = 5,
        accumulator: float = 0.0;

    def advance(frame_dt: float) -> int;
    def alpha -> float;
}
