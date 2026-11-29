import math;

obj Wave {
    has rate: int = 22050,
        samples: list[float] = [];

    def seconds -> float;
}

obj Voice {
    has wave: str = "square",
        pitch: float = 440.0,
        slide: float = 0.0,
        slide_accel: float = 0.0,
        floor_pitch: float = 20.0,
        vibrato_depth: float = 0.0,
        vibrato_rate: float = 6.0,
        duty: float = 0.5,
        duty_sweep: float = 0.0,
        attack: float = 0.0,
        sustain: float = 0.1,
        punch: float = 0.0,
        decay: float = 0.2,
        lowpass: float = 0.0,
        lowpass_sweep: float = 0.0,
        resonance: float = 0.0,
        highpass: float = 0.0,
        arp_time: float = 0.0,
        arp_ratio: float = 1.0,
        repeat: float = 0.0,
        volume: float = 0.8,
        seed: int = 1;

    def length -> float;
}

def:priv envelope(voice: Voice, t: float) -> float;
def render(voice: Voice, rate: int = 22050) -> Wave;
def layered(waves: list[Wave], gains: list[float], starts: list[float], rate: int = 22050) -> Wave;
def echoed(source: Wave, delay: float, feedback: float, count: int) -> Wave;
def driven(source: Wave, drive: float) -> Wave;
def peaked(source: Wave, peak: float = 0.95) -> Wave;
def looped(source: Wave, fade: float) -> Wave;
def fitted(source: Wave, seconds: float) -> Wave;
def resampled(source: Wave, rate: int) -> Wave;
def muffled(source: Wave, cutoff: float) -> Wave;
def loudness_of(source: Wave) -> float;
def made_loud(source: Wave, loudness: float) -> Wave;
