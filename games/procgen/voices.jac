import math;

obj Band {
    has hz: float,
        width: float,
        gain: float;
}

obj Phone {
    has f1: float,
        f2: float,
        f3: float,
        ms: float,
        kind: str,
        av: float = 1.0,
        af: float = 0.0,
        ah: float = 0.0,
        b1: float = 60.0,
        b2: float = 90.0,
        b3: float = 150.0,
        to1: float = 0.0,
        to2: float = 0.0,
        to3: float = 0.0,
        bands: list[Band] = [];

    def sonorant -> bool;

    def vowel -> bool;
    def end_formant(k: int) -> float;
}

def:priv vowel(f1: float, f2: float, f3: float, ms: float) -> Phone;

def:priv glide_vowel(
    f1: float, f2: float, f3: float, ms: float, t1: float, t2: float, t3: float
) -> Phone;

def:priv hiss(
    f1: float, f2: float, f3: float, ms: float, av: float, af: float, bands: list[Band]
) -> Phone;

def:priv plosive(f1: float, f2: float, f3: float, ms: float, av: float, bands: list[Band]) -> Phone;

def:priv sonorant(
    f1: float,
    f2: float,
    f3: float,
    ms: float,
    kind: str,
    av: float,
    b1: float,
    b2: float,
    b3: float,
) -> Phone;

glob PHONES: dict[str, Phone] = {
    "IY": vowel(270.0, 2290.0, 3010.0, 150.0),
    "IH": vowel(390.0, 1990.0, 2550.0, 110.0),
    "EH": vowel(530.0, 1840.0, 2480.0, 130.0),
    "AE": vowel(660.0, 1720.0, 2410.0, 170.0),
    "AA": vowel(730.0, 1090.0, 2440.0, 170.0),
    "AO": vowel(570.0, 840.0, 2410.0, 170.0),
    "UH": vowel(440.0, 1020.0, 2240.0, 110.0),
    "UW": vowel(300.0, 870.0, 2240.0, 150.0),
    "AH": vowel(520.0, 1190.0, 2390.0, 100.0),
    "AX": vowel(500.0, 1400.0, 2400.0, 60.0),
    "ER": vowel(490.0, 1350.0, 1690.0, 160.0),
    "AY": glide_vowel(700.0, 1200.0, 2500.0, 220.0, 300.0, 2200.0, 2900.0),
    "EY": glide_vowel(480.0, 1950.0, 2550.0, 190.0, 300.0, 2250.0, 2900.0),
    "OW": glide_vowel(540.0, 950.0, 2400.0, 200.0, 330.0, 800.0, 2300.0),
    "AW": glide_vowel(720.0, 1250.0, 2500.0, 230.0, 330.0, 850.0, 2300.0),
    "OY": glide_vowel(550.0, 900.0, 2400.0, 230.0, 300.0, 2100.0, 2800.0),
    "M": sonorant(270.0, 1100.0, 2150.0, 70.0, "n", 0.7, 40.0, 200.0, 200.0),
    "N": sonorant(270.0, 1700.0, 2600.0, 60.0, "n", 0.7, 40.0, 200.0, 200.0),
    "NG": sonorant(270.0, 2300.0, 2750.0, 80.0, "n", 0.7, 40.0, 200.0, 200.0),
    "L": sonorant(330.0, 1050.0, 2800.0, 60.0, "l", 0.85, 50.0, 100.0, 280.0),
    "R": sonorant(310.0, 1060.0, 1380.0, 60.0, "l", 0.85, 70.0, 100.0, 120.0),
    "W": sonorant(290.0, 610.0, 2150.0, 60.0, "l", 0.85, 50.0, 80.0, 60.0),
    "Y": sonorant(260.0, 2070.0, 3020.0, 60.0, "l", 0.85, 40.0, 250.0, 500.0),
    "S": hiss(
        320.0,
        1390.0,
        2530.0,
        105.0,
        0.0,
        1.0,
        [Band(hz=5500.0, width=900.0, gain=1.0), Band(hz=8000.0, width=1500.0, gain=0.5)],
    ),
    "Z": hiss(
        320.0,
        1390.0,
        2530.0,
        75.0,
        0.5,
        0.7,
        [Band(hz=5500.0, width=900.0, gain=1.0), Band(hz=8000.0, width=1500.0, gain=0.5)],
    ),
    "SH": hiss(
        300.0,
        1840.0,
        2750.0,
        105.0,
        0.0,
        1.0,
        [
            Band(hz=2600.0, width=400.0, gain=1.0),
            Band(hz=3800.0, width=600.0, gain=0.7),
            Band(hz=6000.0, width=1500.0, gain=0.3),
        ],
    ),
    "ZH": hiss(
        300.0,
        1840.0,
        2750.0,
        70.0,
        0.5,
        0.7,
        [Band(hz=2600.0, width=400.0, gain=1.0), Band(hz=3800.0, width=600.0, gain=0.7)],
    ),
    "F": hiss(
        340.0,
        1100.0,
        2080.0,
        100.0,
        0.0,
        6.0,
        [Band(hz=7000.0, width=3000.0, gain=0.6), Band(hz=3500.0, width=2000.0, gain=0.3)],
    ),
    "V": hiss(220.0, 1100.0, 2080.0, 60.0, 0.6, 0.3, [Band(hz=7000.0, width=3000.0, gain=0.6)]),
    "TH": hiss(
        320.0,
        1290.0,
        2540.0,
        100.0,
        0.0,
        0.4,
        [Band(hz=6500.0, width=3000.0, gain=0.5), Band(hz=3000.0, width=1500.0, gain=0.2)],
    ),
    "DH": hiss(270.0, 1290.0, 2540.0, 50.0, 0.6, 0.25, [Band(hz=6500.0, width=3000.0, gain=0.4)]),
    "HH": Phone(f1=500.0, f2=1500.0, f3=2500.0, ms=70.0, kind="h", av=0.0, ah=1.0),
    "P": plosive(400.0, 1100.0, 2150.0, 90.0, 0.0, [Band(hz=1100.0, width=1500.0, gain=0.5)]),
    "B": plosive(200.0, 1100.0, 2150.0, 70.0, 0.25, [Band(hz=1100.0, width=1500.0, gain=0.4)]),
    "T": plosive(
        400.0,
        1600.0,
        2600.0,
        80.0,
        0.0,
        [Band(hz=4500.0, width=1500.0, gain=1.0), Band(hz=3000.0, width=1000.0, gain=0.4)],
    ),
    "D": plosive(
        200.0,
        1600.0,
        2600.0,
        60.0,
        0.25,
        [Band(hz=4500.0, width=1500.0, gain=0.8), Band(hz=3000.0, width=1000.0, gain=0.4)],
    ),
    "K": plosive(
        300.0,
        1990.0,
        2850.0,
        85.0,
        0.0,
        [Band(hz=2200.0, width=600.0, gain=1.0), Band(hz=3300.0, width=900.0, gain=0.4)],
    ),
    "G": plosive(
        200.0,
        1990.0,
        2850.0,
        65.0,
        0.25,
        [Band(hz=2200.0, width=600.0, gain=0.8), Band(hz=3300.0, width=900.0, gain=0.4)],
    ),
    "CH": plosive(
        300.0,
        1840.0,
        2750.0,
        70.0,
        0.0,
        [
            Band(hz=2600.0, width=400.0, gain=1.0),
            Band(hz=3800.0, width=600.0, gain=0.7),
            Band(hz=6000.0, width=1500.0, gain=0.3),
        ],
    ),
    "JH": plosive(
        200.0,
        1840.0,
        2750.0,
        60.0,
        0.3,
        [Band(hz=2600.0, width=400.0, gain=0.8), Band(hz=3800.0, width=600.0, gain=0.6)],
    ),
    "_": Phone(f1=500.0, f2=1500.0, f3=2500.0, ms=60.0, kind="x", av=0.0),
};

glob VOICELESS_STOPS: list[str] = ["P", "T", "K", "CH"];

glob VOICE_LEVEL: float = 3.0,
     HISS_LEVEL: float = 0.25,
     BURST_LEVEL: float = 2.5,
     BREATH_LEVEL: float = 0.4,
     UPPER_LEVEL: float = 5.0,
     BRIGHTEN: float = 0.3;
def words_of_sound(path: str) -> str;

glob SPOKEN: dict[str, list[str]] = {
    "one": ["W", "AH", "N"],
    "two": ["T", "UW"],
    "three": ["TH", "R", "IY"],
    "four": ["F", "AO", "R"],
    "five": ["F", "AY", "V"],
    "six": ["S", "IH", "K", "S"],
    "seven": ["S", "EH", "V", "AX", "N"],
    "eight": ["EY", "T"],
    "nine": ["N", "AY", "N"],
    "ten": ["T", "EH", "N"],
    "zero": ["Z", "IY", "R", "OW"],
    "you": ["Y", "UW"],
    "the": ["DH", "AX"],
    "fight": ["F", "AY", "T"],
    "excellent": ["EH", "K", "S", "AX", "L", "AX", "N", "T"],
    "impressive": ["IH", "M", "P", "R", "EH", "S", "IH", "V"],
    "perfect": ["P", "ER", "F", "EH", "K", "T"],
    "lead": ["L", "IY", "D"],
    "minute": ["M", "IH", "N", "IH", "T"],
    "minutes": ["M", "IH", "N", "IH", "T", "S"],
    "prepare": ["P", "R", "IY", "P", "EH", "R"],
    "to": ["T", "AX"],
    "lose": ["L", "UW", "Z"],
    "win": ["W", "IH", "N"],
    "humiliation": ["HH", "Y", "UW", "M", "IH", "L", "IY", "EY", "SH", "AX", "N"],
    "accuracy": ["AE", "K", "Y", "ER", "AX", "S", "IY"],
    "gauntlet": ["G", "AO", "N", "T", "L", "AX", "T"],
    "frags": ["F", "R", "AE", "G", "Z"],
    "sudden": ["S", "AH", "D", "AX", "N"],
    "death": ["D", "EH", "TH"],
    "taken": ["T", "EY", "K", "AX", "N"],
    "tied": ["T", "AY", "D"],
    "lost": ["L", "AO", "S", "T"],
    "limit": ["L", "IH", "M", "IH", "T"],
    "remaining": ["R", "IY", "M", "EY", "N", "IH", "NG"],
    "left": ["L", "EH", "F", "T"],
    "assist": ["AX", "S", "IH", "S", "T"],
    "defense": ["D", "IH", "F", "EH", "N", "S"],
    "capture": ["K", "AE", "P", "CH", "ER"],
    "flag": ["F", "L", "AE", "G"],
    "red": ["R", "EH", "D"],
    "blue": ["B", "L", "UW"],
    "team": ["T", "IY", "M"],
    "scores": ["S", "K", "AO", "R", "Z"],
    "returned": ["R", "IH", "T", "ER", "N", "D"],
    "your": ["Y", "AO", "R"],
    "has": ["HH", "AE", "Z"],
    "denied": ["D", "IH", "N", "AY", "D"],
    "fraglimit": ["F", "R", "AE", "G", "L", "IH", "M", "IH", "T"],
    "timelimit": ["T", "AY", "M", "L", "IH", "M", "IH", "T"],
    "hit": ["HH", "IH", "T"],
    "laugh": ["L", "AE", "F"],
    "intro": ["IH", "N", "T", "R", "OW"],
    "go": ["G", "OW"],
    "game": ["G", "EY", "M"],
    "over": ["OW", "V", "ER"],
    "victory": ["V", "IH", "K", "T", "ER", "IY"],
    "holy": ["HH", "OW", "L", "IY"],
    "shit": ["SH", "IH", "T"],
};
def word_phones(word: str) -> list[str];

obj Resonator {
    has a: float = 1.0,
        b: float = 0.0,
        c: float = 0.0,
        y1: float = 0.0,
        y2: float = 0.0;

    def tune(hz: float, width: float, rate: int, peak: bool = False);

    def run(x: float) -> float;
}

obj Antiresonator {
    has a: float = 1.0,
        b: float = 0.0,
        c: float = 0.0,
        x1: float = 0.0,
        x2: float = 0.0;

    def tune(hz: float, width: float, rate: int);

    def run(x: float) -> float;
}

obj Segment {
    has name: str,
        start: int,
        end: int;

    def phone -> Phone;
}

obj Frame {
    has f: list[float],
        b: list[float],
        av: float = 0.0,
        af: float = 0.0,
        ah: float = 0.0,
        nasal: float = 0.0,
        f0: float = 100.0,
        bands: list[Band] = [];
}

def:priv word_final(phones: list[str], i: int) -> bool;
def:priv lay_out(phones: list[str], rate: int, pace: float) -> list[Segment];
def:priv frames_of(
    segments: list[Segment], total: int, rate: int, pitch: float, stress_at: float
) -> list[Frame];
def speak_phones(phones: list[str], rate: int, pitch: float, pace: float, seed: int) -> Wave;
def phones_of(text: str) -> list[str];
def speak(text: str, seconds: float, rate: int, pitch: float, seed: int) -> Wave;
def spoken(path: str) -> bool;
def spoken_line(path: str, seconds: float, rate: int) -> Wave;
