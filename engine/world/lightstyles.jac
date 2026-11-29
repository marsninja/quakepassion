glob STYLE_PATTERNS: list[str] = [
    "m",
    "mmnmmommommnonmmonqnmmo",
    "abcdefghijklmnopqrstuvwxyzyxwvutsrqponmlkjihgfedcba",
    "mmmmmaaaaammmmmaaaaaabcdefgabcdefg",
    "mamamamamama",
    "jklmnopqrstuvwxyzyxwvutsrqponmlkj",
    "nmonqnmomnmomomno",
    "mmmaaaabcdefgmmmmaaaammmaamm",
    "mmmaaammmaaammmabcdefaaaammmmabcdefmmmaaaa",
    "aaaaaaaazzzzzzzz",
    "mmamammmmammamamaaamammma",
    "abcdefghijklmnopqrrqponmlkjihgfedcba",
];
def letter_scale(letter: str, game: str = "q2") -> float;

node LightStyles {
    has game: str = "q2",
        patterns: dict[int, str] = {},
        values: dict[int, float] = {},
        clock: float = 0.0,
        frame: int = -1,
        serial: int = 0;
    def refresh;
}

edge HasLightStyles: World --> LightStyles {}

node LightSwitch {
    has style: int,
        on: bool = True,
        activation: Signal = Signal();
}

edge Switches: LightStyles --> LightSwitch {}

node LightRamp {
    has style: int,
        first: int,
        last: int,
        speed: float,
        toggle: bool = False,
        clock: float = -1.0,
        activation: Signal = Signal();
}

edge Ramps: LightStyles --> LightRamp {}

walker LightStyleTick {
    has dt: float;

    can begin with World entry;

    can play with LightStyles entry;
}

def load_light_styles(world: World, bsp: Bsp) -> LightStyles | None;
