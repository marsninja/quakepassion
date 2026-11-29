impl RawStream.samples(rate: int, width: int, channels: int, data: bytes) {
    if rate <= 0 or width not in [1, 2] or channels not in [1, 2] {
        return;
    }
    if rate != self.rate or width != self.width or channels != self.channels {
        self.close();
        self.rate = rate;
        self.width = width;
        self.channels = channels;
        self.block = max(256, rate // 20) * width * channels;
    }
    whole = len(data) - len(data) % (width * channels);
    self.queue = self.queue + data[:whole];
}

impl RawStream.queued_frames -> int {
    if self.width <= 0 or self.channels <= 0 {
        return 0;
    }
    return len(self.queue) // (self.width * self.channels);
}

impl RawStream.pump(drain: bool = False) {
    if self.block <= 0 {
        return;
    }
    frame = self.width * self.channels;
    if self.stream is None {
        if not self.queue {
            return;
        }
        SetAudioStreamBufferSizeDefault(i32(self.block // frame));
        created = LoadAudioStream(u32(self.rate), u32(self.width * 8), u32(self.channels));
        SetAudioStreamBufferSizeDefault(i32(0));
        if not IsAudioStreamValid(created) {
            self.queue = b"";
            return;
        }
        self.stream = created;
    }
    stream = self.stream;
    if stream is None {
        return;
    }
    SetAudioStreamVolume(stream, f32(max(0.0, min(1.0, self.gain))));
    while self.queue and IsAudioStreamProcessed(stream) {
        if len(self.queue) < self.block and not drain {
            break;
        }
        chunk = self.queue[:self.block];
        self.queue = self.queue[self.block:];
        UpdateAudioStream(stream, chunk, i32(len(chunk) // frame));
        if not IsAudioStreamPlaying(stream) {
            PlayAudioStream(stream);
        }
    }
}

impl RawStream.clear {
    self.queue = b"";
    stream = self.stream;
    if stream is not None {
        StopAudioStream(stream);
    }
}

impl RawStream.close {
    stream = self.stream;
    if stream is not None {
        StopAudioStream(stream);
        UnloadAudioStream(stream);
    }
    self.stream = None;
    self.queue = b"";
    self.rate = 0;
    self.width = 0;
    self.channels = 0;
    self.block = 0;
}

impl music_path(name: str) -> str {
    path = name.replace("\\", "/");
    last = path.split("/")[-1];
    if "." not in last {
        path += ".wav";
    }
    return path;
}

impl level_music(bsp: Bsp) -> LevelMusic {
    found = LevelMusic();
    if not bsp.entities {
        return found;
    }
    fields = bsp.entities[0].fields;
    if bsp.game == "q3" {
        words = fields.get("music", "").split();
        if words {
            found.intro = words[0];
        }
        if len(words) > 1 {
            found.loop = words[1];
        }
    } elif bsp.game in ["q1", "q2"] {
        words = fields.get("sounds", "").split();
        if words and words[0].isdigit() {
            found.cd_track = int(words[0]);
        }
    }
    return found;
}

impl cd_track_names(track: int) -> list[str] {
    number = ("0" if track < 10 else "") + str(track);
    return ["music/track" + number + ".ogg", "music/track" + number + ".wav"];
}

impl BackgroundTrack.start(library: AssetLibrary, intro: str, loop: str = "", once: bool = False) {
    if not loop {
        loop = intro;
    }
    self.playing = False;
    self.data = b"";
    if not intro {
        return;
    }
    self.loop = "" if once else loop;
    path = music_path(intro);
    try {
        data = library.read(path);
        pcm = parse_wav_pcm(data);
    } except Exception as error {
        if path not in self.warned {
            self.warned.add(path);
            print("WARNING: couldn't open music file", path, str(error));
        }
        return;
    }
    self.name = path;
    self.data = data;
    self.pcm = pcm;
    self.position = 0;
    self.playing = pcm.length > 0;
}

impl BackgroundTrack.stop {
    self.playing = False;
    self.data = b"";
    self.loop = "";
    self.name = "";
}

impl BackgroundTrack.update(library: AssetLibrary, channel: RawStream, ahead: float = 0.2) {
    guard = 0;
    while self.playing and guard < 4 {
        guard += 1;
        pcm = self.pcm;
        queued = channel.queued_frames() if channel.rate == pcm.rate else 0;
        wanted = int(float(pcm.rate) * ahead) - queued;
        if wanted <= 0 {
            return;
        }
        frame = pcm.frame_bytes();
        available = (pcm.length - self.position) // frame;
        count = min(wanted, available);
        if count > 0 {
            start = pcm.offset + self.position;
            channel.samples(
                pcm.rate, pcm.width, pcm.channels, self.data[start:start + count * frame]
            );
            self.position += count * frame;
        }
        if self.position >= pcm.length {
            if self.loop {
                following = self.loop;
                self.start(library, following, following);
            } else {
                self.stop();
            }
        } elif count >= wanted {
            return;
        }
    }
}
