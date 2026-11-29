import math;

glob SCALES: dict[str, list[int]] = {
    "minor": [0, 2, 3, 5, 7, 8, 10],
    "phrygian": [0, 1, 3, 5, 7, 8, 10],
    "dorian": [0, 2, 3, 5, 7, 9, 10],
    "harmonic": [0, 2, 3, 5, 7, 8, 11],
    "locrian": [0, 1, 3, 5, 6, 8, 10],
};

def hertz(midi: float) -> float;

obj Mix {
    has rate: int,
        samples: list[float] = [];

    def add(wave: Wave, start: float, gain: float);
    def add_wrapped(wave: Wave, start: float, gain: float);
}

def pluck(pitch: float, seconds: float, rate: int, seed: int, damping: float = 0.996) -> Wave;
def reverb(source: list[float], rate: int, size: float, wet: float) -> list[float];

obj Score {
    has seed: int,
        tonic: int,
        scale: list[int],
        tempo: float,
        bars: int,
        chords: list[int],
        rate: int;

    def beat -> float;

    def bar -> float;
    def note(chord: int, degree: int, octave: int) -> float;

    def unit(label: str, index: int) -> float;
}

def score_for(name: str, game: str, seconds: float, rate: int) -> Score;

def:priv kick(rate: int, seed: int) -> Wave;

def:priv snare(rate: int, seed: int) -> Wave;

def:priv hat(rate: int, seed: int, open_hat: bool) -> Wave;

def:priv clang(rate: int, seed: int, pitch: float) -> Wave;
def:priv dark_ambient(score: Score, mix: Mix);
def:priv industrial_metal(score: Score, mix: Mix);
def:priv electronic(score: Score, mix: Mix);
def make_track(name: str, game: str, seconds: float, rate: int = 22050) -> Wave;
