import math;

obj Tone {
    has seed: int,
        seconds: float,
        rate: int,
        words: str = "";

    def pick(count: int, label: str) -> int;

    def amount(label: str, low: float, high: float) -> float;

    def voice_seed(label: str) -> int;
}

obj SoundBook {
    has shelf: Families | None = None;

    def families -> Families;

    def choose(path: str) -> str;
}

glob _sound_book: SoundBook = SoundBook();

def sound_family(path: str) -> str;
def creature_size(path: str) -> float;

def:priv explosion(tone: Tone) -> Wave;

def:priv gunshot(tone: Tone) -> Wave;

def:priv launch(tone: Tone) -> Wave;

def:priv spike(tone: Tone) -> Wave;

def:priv lightning(tone: Tone) -> Wave;

def:priv ricochet(tone: Tone) -> Wave;

def:priv melee(tone: Tone) -> Wave;

def:priv pickup(tone: Tone) -> Wave;

def:priv mover(tone: Tone) -> Wave;

def:priv button(tone: Tone) -> Wave;
def:priv ambient(tone: Tone) -> Wave;

def:priv water(tone: Tone) -> Wave;

def:priv step(tone: Tone) -> Wave;

def:priv teleport(tone: Tone) -> Wave;

def:priv interface(tone: Tone) -> Wave;
def:priv creature(tone: Tone) -> Wave;

def:priv gore(tone: Tone) -> Wave;

def:priv fire(tone: Tone) -> Wave;
def make_sound(
    path: str, seconds: float, rate: int, loops: bool, game: str, loudness: float = 0.0
) -> Wave;
def sound_calibration(game: str, family: str) -> tuple[float, float];
def tilted(source: Wave, tilt: float) -> Wave;
