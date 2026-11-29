impl Phone.sonorant -> bool {
    return self.kind in ["v", "d", "n", "l"];
}

impl Phone.vowel -> bool {
    return self.kind in ["v", "d"];
}

impl Phone.end_formant(k: int) -> float {
    if self.kind == "d" {
        return [self.to1, self.to2, self.to3][k];
    }
    return [self.f1, self.f2, self.f3][k];
}

impl vowel(f1: float, f2: float, f3: float, ms: float) -> Phone {
    return Phone(f1=f1, f2=f2, f3=f3, ms=ms, kind="v");
}

impl glide_vowel(
    f1: float, f2: float, f3: float, ms: float, t1: float, t2: float, t3: float
) -> Phone {
    return Phone(f1=f1, f2=f2, f3=f3, ms=ms, kind="d", to1=t1, to2=t2, to3=t3);
}

impl hiss(
    f1: float, f2: float, f3: float, ms: float, av: float, af: float, bands: list[Band]
) -> Phone {
    return Phone(f1=f1, f2=f2, f3=f3, ms=ms, kind="f", av=av, af=af, bands=bands);
}

impl plosive(f1: float, f2: float, f3: float, ms: float, av: float, bands: list[Band]) -> Phone {
    return Phone(f1=f1, f2=f2, f3=f3, ms=ms, kind="s", av=av, bands=bands);
}

impl sonorant(
    f1: float,
    f2: float,
    f3: float,
    ms: float,
    kind: str,
    av: float,
    b1: float,
    b2: float,
    b3: float,
) -> Phone {
    return Phone(f1=f1, f2=f2, f3=f3, ms=ms, kind=kind, av=av, b1=b1, b2=b2, b3=b3);
}

impl words_of_sound(path: str) -> str {
    stem = path.lower().split("/")[-1].rsplit(".", 1)[0];
    parts = stem.replace("-", "_").split("_");
    if len(parts) > 1 and len(parts[-1]) == 1 and parts[-1].isalpha() {
        parts = parts[:-1];
    }
    numbers = {
        "0": "zero",
        "1": "one",
        "2": "two",
        "3": "three",
        "4": "four",
        "5": "five",
        "6": "six",
        "7": "seven",
        "8": "eight",
        "9": "nine",
        "10": "ten",
    };
    made: list[str] = [];
    for part in parts {
        if part in numbers {
            made.append(numbers[part]);
        } elif part {
            made.append("".join([c for c in part if c.isalpha()]));
        }
    }
    return " ".join([w for w in made if w]);
}

impl word_phones(word: str) -> list[str] {
    if word in SPOKEN {
        return SPOKEN[word];
    }
    out: list[str] = [];
    w = word.lower();
    i = 0;
    pairs = {
        "th": ["TH"],
        "sh": ["SH"],
        "ch": ["CH"],
        "ng": ["NG"],
        "ee": ["IY"],
        "ea": ["IY"],
        "oo": ["UW"],
        "ou": ["AW"],
        "ow": ["OW"],
        "ai": ["EY"],
        "ay": ["EY"],
        "er": ["ER"],
        "ir": ["ER"],
        "ur": ["ER"],
        "ar": ["AA", "R"],
        "or": ["AO", "R"],
        "ph": ["F"],
        "ck": ["K"],
        "qu": ["K", "W"],
        "oa": ["OW"],
        "ie": ["IY"],
        "oi": ["OY"],
        "oy": ["OY"],
    };
    singles = {
        "a": ["AE"],
        "e": ["EH"],
        "i": ["IH"],
        "o": ["AA"],
        "u": ["AH"],
        "y": ["IY"],
        "b": ["B"],
        "c": ["K"],
        "d": ["D"],
        "f": ["F"],
        "g": ["G"],
        "h": ["HH"],
        "j": ["JH"],
        "k": ["K"],
        "l": ["L"],
        "m": ["M"],
        "n": ["N"],
        "p": ["P"],
        "q": ["K"],
        "r": ["R"],
        "s": ["S"],
        "t": ["T"],
        "v": ["V"],
        "w": ["W"],
        "x": ["K", "S"],
        "z": ["Z"],
    };
    while i < len(w) {
        if i + 1 < len(w) and w[i:i + 2] in pairs {
            out.extend(pairs[w[i:i + 2]]);
            i += 2;
            continue;
        }
        letter = w[i];
        if letter == "e" and i == len(w) - 1 and i > 0 and w[i - 1] not in "aeiou" {
            i += 1;
            continue;
        }
        if letter == "y" and i == 0 {
            out.append("Y");
        } else {
            out.extend(singles.get(letter, []));
        }
        i += 1;
    }
    return out;
}

impl Resonator.tune(hz: float, width: float, rate: int, peak: bool = False) {
    r = math.exp(-math.pi * width / float(rate));
    self.c = -r * r;
    self.b = 2.0 * r * math.cos(2.0 * math.pi * hz / float(rate));
    if peak {
        w = 2.0 * math.pi * hz / float(rate);
        self.a = (1.0 - r) * math.sqrt(1.0 - 2.0 * r * math.cos(2.0 * w) + r * r);
    } else {
        self.a = 1.0 - self.b - self.c;
    }
}

impl Resonator.run(x: float) -> float {
    y = self.a * x + self.b * self.y1 + self.c * self.y2;
    self.y2 = self.y1;
    self.y1 = y;
    return y;
}

impl Antiresonator.tune(hz: float, width: float, rate: int) {
    r = math.exp(-math.pi * width / float(rate));
    c = -r * r;
    b = 2.0 * r * math.cos(2.0 * math.pi * hz / float(rate));
    a = 1.0 - b - c;
    self.a = 1.0 / a;
    self.b = -b / a;
    self.c = -c / a;
}

impl Antiresonator.run(x: float) -> float {
    y = self.a * x + self.b * self.x1 + self.c * self.x2;
    self.x2 = self.x1;
    self.x1 = x;
    return y;
}

impl Segment.phone -> Phone {
    return PHONES.get(self.name, PHONES["_"]);
}

impl word_final(phones: list[str], i: int) -> bool {
    return i == len(phones) - 1 or phones[i + 1] == "_";
}

impl lay_out(phones: list[str], rate: int, pace: float) -> list[Segment] {
    made: list[Segment] = [];
    at = int(0.02 * float(rate));
    last_vowel = -1;
    for (i, name) in enumerate(phones) {
        if PHONES.get(name, PHONES["_"]).vowel() {
            last_vowel = i;
        }
    }
    for (i, name) in enumerate(phones) {
        p = PHONES.get(name, PHONES["_"]);
        ms = p.ms * pace;
        if i == last_vowel {
            ms *= 1.4;
        }
        if p.kind in ["n", "l", "f"] and word_final(phones, i) {
            ms *= 2.5;
        }
        if p.kind == "f" and (i == 0 or phones[i - 1] == "_") {
            ms *= 1.5;
        }
        if name in VOICELESS_STOPS and word_final(phones, i) {
            ms += 50.0;
        }
        count = int(ms / 1000.0 * float(rate));
        made.append(Segment(name=name, start=at, end=at + count));
        at += count;
    }
    return made;
}

impl frames_of(
    segments: list[Segment], total: int, rate: int, pitch: float, stress_at: float
) -> list[Frame] {
    step = int(0.005 * float(rate));
    made: list[Frame] = [];
    which = 0;
    blend = int(0.045 * float(rate));
    overlap = 0.05 * float(rate);
    for k in range(total // step + 2) {
        n = k * step;
        while which < len(segments) - 1 and n >= segments[which].end {
            which += 1;
        }
        seg = segments[which];
        p = seg.phone();
        before = segments[which - 1].phone() if which > 0 else PHONES["_"];
        after = segments[which + 1].phone() if which + 1 < len(segments) else PHONES["_"];
        before_name = segments[which - 1].name if which > 0 else "_";
        span = max(1, seg.end - seg.start);
        t = float(n - seg.start) / float(span);
        f = [p.f1, p.f2, p.f3];
        if p.kind == "d" {
            glide = min(1.0, max(0.0, (t - 0.25) / 0.6));
            for i in range(3) {
                f[i] = f[i] + (p.end_formant(i) - f[i]) * glide;
            }
        }
        if which > 0 and n - seg.start < blend and before.kind != "x" {
            w = 1.0 - float(n - seg.start) / float(blend);
            for i in range(3) {
                f[i] = f[i] + (before.end_formant(i) - f[i]) * 0.5 * w;
            }
        }
        if which + 1 < len(segments) and seg.end - n < blend and after.kind != "x" {
            w = 1.0 - float(seg.end - n) / float(blend);
            nf = [after.f1, after.f2, after.f3];
            for i in range(3) {
                f[i] = f[i] + (nf[i] - f[i]) * 0.5 * w;
            }
        }
        av = p.av;
        af = p.af * HISS_LEVEL;
        ah = p.ah;
        bands = p.bands;
        nasal = 1.0 if p.kind == "n" else 0.0;
        if p.vowel() and after.kind == "n" and t > 0.5 {
            nasal = (t - 0.5) * 2.0;
        }
        if p.kind == "s" {
            burst = int(0.015 * float(rate));
            release = 0;
            if seg.name in VOICELESS_STOPS and (which == len(segments) - 1 or after.kind == "x") {
                release = int(0.05 * float(rate));
            }
            closed = seg.end - burst - release;
            if n < closed {
                af = 0.0;
            } elif n < closed + burst {
                af = BURST_LEVEL;
                av = 0.0;
            } else {
                af = 0.0;
                av = 0.0;
                ah = 0.8 * (1.0 - float(n - closed - burst) / float(max(1, release)));
            }
        }
        if before_name in VOICELESS_STOPS
            and p.kind in ["v", "d", "l"]
            and float(n - seg.start) < 0.05 * float(rate)
        {
            ah = 0.7;
            av = av * float(n - seg.start) / (0.05 * float(rate));
        }
        if p.sonorant() and before.kind == "f" and float(n - seg.start) < overlap {
            w = float(n - seg.start) / overlap;
            av = av * w;
            af = before.af * HISS_LEVEL * (1.0 - w);
            bands = before.bands;
        }
        if p.sonorant() and after.kind == "f" and float(seg.end - n) < overlap {
            av = av * (0.3 + 0.7 * float(seg.end - n) / overlap);
        }
        if p.kind == "f" and (which == 0 or before.kind == "x") {
            af = af * min(1.0, float(n - seg.start) / (0.04 * float(rate)))
                if n >= seg.start
                else 0.0;
        }
        if p.sonorant() {
            nearness = float(min(n - seg.start, seg.end - n)) / (0.012 * float(rate));
            av = av * min(1.0, 0.35 + nearness);
        }
        line_t = float(n) / float(max(1, total));
        f0 = pitch * (1.0 + 0.25 * line_t / max(0.01, stress_at));
        if line_t >= stress_at {
            f0 = pitch * (1.25 - 0.45 * (line_t - stress_at) / max(0.01, 1.0 - stress_at));
        }
        made.append(
            Frame(f=f, b=[p.b1, p.b2, p.b3], av=av, af=af, ah=ah, nasal=nasal, f0=f0, bands=bands)
        );
    }
    return made;
}

impl speak_phones(phones: list[str], rate: int, pitch: float, pace: float, seed: int) -> Wave {
    if not phones {
        return Wave(rate=rate, samples=[0.0]);
    }
    segments = lay_out(phones, rate, pace);
    total = segments[-1].end + int(0.05 * float(rate));
    frames = frames_of(segments, total, rate, pitch, 0.3);
    step = int(0.005 * float(rate));
    cascade = [Resonator(), Resonator(), Resonator(), Resonator(), Resonator()];
    nasal_pole = Resonator();
    nasal_zero = Antiresonator();
    hisses = [Resonator(), Resonator(), Resonator()];
    upper = [Resonator(), Resonator(), Resonator()];
    upper[0].tune(3500.0, 300.0, rate, True);
    upper[1].tune(4500.0, 400.0, rate, True);
    upper[2].tune(5500.0, 600.0, rate, True);
    state = mix32(seed) | 1;
    phase = 0.0;
    flow_before = 0.0;
    source_before = 0.0;
    samples: list[float] = [0.0] * total;
    for n in range(total) {
        frame = frames[min(len(frames) - 1, n // step)];
        if n % step == 0 {
            for i in range(3) {
                cascade[i].tune(frame.f[i], frame.b[i], rate);
            }
            cascade[3].tune(3300.0, 250.0, rate);
            cascade[4].tune(3750.0, 200.0, rate);
            nasal_pole.tune(270.0, 100.0, rate);
            nasal_zero.tune(270.0 + 780.0 * frame.nasal, 100.0, rate);
            for (i, band) in enumerate(frame.bands) {
                if i < 3 {
                    hisses[i].tune(band.hz, band.width, rate, True);
                }
            }
        }
        f0 = frame.f0 * (1.0 + 0.004 * math.sin(float(n) * 2.0 * math.pi * 5.0 / float(rate)));
        phase += f0 / float(rate);
        if phase >= 1.0 {
            phase -= 1.0;
        }
        airflow = 0.0;
        if phase < 0.6 {
            x = phase / 0.6;
            airflow = 6.75 * x * x * (1.0 - x);
        }
        source = (airflow - flow_before) * float(rate) / f0 * 0.05 * frame.av;
        flow_before = airflow;
        state = (state * 1103515245 + 12345) & 2147483647;
        white = float(state) / 1073741824.0 - 1.0;
        breath = white
            * (frame.ah + 0.05 * frame.av)
            * (1.0 if phase < 0.6 else 0.5)
            * BREATH_LEVEL;
        voice = nasal_zero.run(nasal_pole.run(source * VOICE_LEVEL + breath));
        for resonance in cascade {
            voice = resonance.run(voice);
        }
        rising = source - source_before;
        source_before = source;
        voice += UPPER_LEVEL
            * (upper[0].run(rising) - upper[1].run(rising) * 0.7 + upper[2].run(rising) * 0.4);
        hissed = 0.0;
        if frame.af > 0.0 {
            for (i, band) in enumerate(frame.bands) {
                if i < 3 {
                    hissed += hisses[i].run(white) * band.gain * (1.0 if i % 2 == 0 else -1.0);
                }
            }
            hissed = hissed * frame.af;
        }
        samples[n] = voice + hissed;
    }
    for n in range(total - 1, 0, -1) {
        samples[n] = samples[n] - BRIGHTEN * samples[n - 1];
    }
    return Wave(rate=rate, samples=samples);
}

impl phones_of(text: str) -> list[str] {
    phones: list[str] = [];
    for word in text.split() {
        if phones {
            phones.append("_");
        }
        phones.extend(word_phones(word));
    }
    return phones;
}

impl speak(text: str, seconds: float, rate: int, pitch: float, seed: int) -> Wave {
    phones = phones_of(text);
    if not phones {
        return Wave(rate=rate, samples=[0.0] * max(1, int(seconds * float(rate))));
    }
    natural = speak_phones(phones, rate, pitch, 1.0, seed);
    room = seconds * 0.8;
    pace = min(1.1, max(0.5, room / max(0.05, natural.seconds())));
    if abs(pace - 1.0) < 0.05 {
        return natural;
    }
    return speak_phones(phones, rate, pitch, pace, seed);
}

impl spoken(path: str) -> bool {
    lower = path.lower();
    if "/feedback/" in lower {
        leaf = lower.split("/")[-1];
        for noise in ["hit", "beep", "accuracy_", "tick"] {
            if leaf.startswith(noise) {
                return False;
            }
        }
        return True;
    }
    return "/announce/" in lower or "/teamplay/voc_" in lower or "/vo/" in lower;
}

impl spoken_line(path: str, seconds: float, rate: int) -> Wave {
    seed = hash_label(16, path.lower());
    text = words_of_sound(path);
    voice = speak(text, max(0.3, seconds), rate, 72.0, seed);
    return peaked(fitted(echoed(voice, 0.09, 0.25, 3), max(0.3, seconds)), 0.9);
}
