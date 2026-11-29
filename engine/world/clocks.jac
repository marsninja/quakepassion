node Readout {
    has message: str = "";
}

node Glyph {
    has position: int,
        faces: list[int] = [];
}

edge Spells: Readout --> Glyph {}

node Clock {
    has counting_up: bool = False,
        counting_down: bool = False,
        style: int = 0,
        count: int = 0,
        value: int = 0,
        limit: int = 0,
        running: bool = False,
        multi_use: bool = False,
        start_off: bool = False,
        clock: float = 0.0,
        activation: Signal = Signal();
}

edge Shows: Clock --> Readout {}

edge HasClock: World --> Clock {}

def clock_text(style: int, value: int) -> str;

def right_align(value: int) -> str;

def zero_pad(value: int) -> str;
def glyph_frame(message: str, position: int) -> int;

walker ClockTick {
    has bsp: Bsp,
        dt: float;

    can begin with World entry;

    can count with Clock entry;
}

def load_clocks(world: World, bsp: Bsp);
