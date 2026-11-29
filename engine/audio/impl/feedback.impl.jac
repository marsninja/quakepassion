impl sound_falloff(game: str, distance: float, attenuation: float, looping: bool) -> float {
    if attenuation <= 0.0 {
        return 1.0;
    }
    if game == "q2" {
        rate = 0.003 if looping or attenuation == 3.0 else attenuation * 0.0005;
        return max(0.0, 1.0 - max(0.0, distance - 80.0) * rate);
    }
    if game == "q3" {
        return max(0.0, 1.0 - max(0.0, distance - 80.0) * 0.0008);
    }
    return max(0.0, 1.0 - distance * attenuation / 1000.0);
}

impl named_game(path: str) -> str {
    return path[:2] if len(path) > 3 and path[2] == ":" and path[:2] in ["q1", "q2", "q3"] else "";
}

impl unnamed(path: str) -> str {
    return path[3:] if named_game(path) else path;
}

impl q2_client_sound(player: Player, state: CombatState) -> str {
    if player.health <= 0 {
        return "";
    }
    if state.game == "q2" and player.water_depth > 0 and player.liquid_kind in [2, 3] {
        return "sound/player/fry.wav";
    }
    held = selected_weapon(state);
    if shot_game(state, held) != "q2" {
        return "";
    }
    hum = q2_weapon_hum(state, held.key);
    return weapon_cue(state, "q2", hum) if hum else "";
}

impl q2_weapon_hum(state: CombatState, key: str) -> str {
    if key == "railgun" {
        return "sound/weapons/rg_hum.wav";
    }
    if key == "bfg" {
        return "sound/weapons/bfg_hum.wav";
    }
    if key == "hyperblaster" and state.firing and state.cooldown > 0.0 {
        return "sound/weapons/hyprbl1a.wav";
    }
    if key == "chaingun" and state.spin > 0 {
        return "sound/weapons/chngnl1a.wav";
    }
    if key == "handgrenade" and state.grenade_phase in [2, 3] {
        return "sound/weapons/hgrenc1b.wav";
    }
    return "";
}

impl Feedback.declare(shell: Shell) {
    self.volume = shell.register(self.volume);
    self.music_volume = shell.register(self.music_volume);
}

impl Feedback.open(
    game: str, directory: str, weapons: list[str] = [], missiles: dict[str, str] = {}
) {
    InitAudioDevice();
    self.ready = IsAudioDeviceReady();
    if not self.ready {
        return;
    }
    if game == "passion" {
        catalog = AssetCatalog(game=game, directory=directory);
        self.catalog = catalog;
        library = catalog.source("q1");
        for other in ["q2", "q3"] {
            try {
                catalog.source(other);
            } except Exception as error {
                print("Sounds unavailable:", other, str(error));
            }
        }
    } else {
        library = AssetLibrary(game=game);
        library.open(directory);
    }
    self.library = library;
    self.game = game;
    self.missiles = missiles;
    names = ["sound/weapons/shotgn2.wav", "sound/player/pain1.wav", "sound/items/itembk2.wav"];
    if game == "q2" {
        names = [
            "sound/weapons/Sshotf1b.wav",
            "sound/player/male/pain100_1.wav",
            "sound/items/pkup.wav",
        ];
    }
    if game == "q3" {
        names = [
            "sound/weapons/shotgun/sshotf1b.wav",
            "sound/player/sarge/pain25_1.wav",
            "sound/items/n_health.wav",
        ];
    }
    names.extend(weapons);
    try {
        for name in names {
            data = self.read(name);
            wave = LoadWaveFromMemory(".wav", data, i32(len(data)));
            if wave.data == u64(0) {
                raise ValueError("Cannot decode sound: " + name);
            }
            self.sounds.append(LoadSoundFromWave(wave));
            UnloadWave(wave);
        }
    } except Exception {
        self.close();
        raise;
    }
}

impl Feedback.read(path: str) -> bytes {
    archive = self.archive_of(path);
    if archive is None {
        raise ValueError("No sounds are open");
    }
    return archive.read(unnamed(path));
}

impl Feedback.exists(path: str) -> bool {
    archive = self.archive_of(path);
    return archive is not None and archive.exists(unnamed(path));
}

impl Feedback.archive_of(path: str) -> AssetLibrary | None {
    catalog = self.catalog;
    if catalog is not None {
        if named_game(path) {
            return catalog.source(named_game(path));
        }
        for game in ["q1", "q2", "q3"] {
            library = catalog.source(game);
            if library.exists(path) {
                return library;
            }
        }
    }
    return self.library;
}

impl Feedback.play(kind: int, gain: float = 1.0) {
    if not self.ready or kind < 0 or kind >= len(self.sounds) {
        return;
    }
    sound = self.sounds[kind];
    SetSoundVolume(sound, f32(self.volume.number * gain));
    SetSoundPitch(sound, f32(1.8 if kind == 2 else 1.0));
    PlaySound(sound);
}

impl Feedback.play_path(path: str, gain: float = 1.0, pan: float = 0.0) {
    library = self.library;
    if not self.ready or library is None or not path or path in self.unavailable {
        return;
    }
    if path not in self.named {
        try {
            data = self.read(path);
            wave = LoadWaveFromMemory(".wav", data, i32(len(data)));
            if wave.data == u64(0) {
                raise ValueError("Cannot decode sound: " + path);
            }
            self.named[path] = LoadSoundFromWave(wave);
            UnloadWave(wave);
        } except Exception as error {
            print("Sound unavailable:", path, str(error));
            self.unavailable.add(path);
            return;
        }
    }
    sound = self.named[path];
    SetSoundVolume(sound, f32(self.volume.number * max(0.0, min(1.0, gain))));
    SetSoundPan(sound, f32(max(-1.0, min(1.0, pan))));
    SetSoundPitch(sound, f32(1.0));
    PlaySound(sound);
}

impl Feedback.ambient(path: str, level: int, dt: float, paused: bool = False) {
    library = self.library;
    if not self.ready or library is None or path in self.unavailable {
        return;
    }
    target = float(level) * 0.3;
    if target < 8.0 {
        target = 0.0;
    }
    current = self.ambient_levels.get(path, 0.0);
    step = 100.0 * dt;
    current = min(target, current + step) if current < target else max(target, current - step);
    self.ambient_levels[path] = current;
    if path not in self.ambience {
        if current <= 0.0 {
            return;
        }
        try {
            if path not in self.clips {
                self.clips[path] = streamable_wav(self.read(path));
            }
            data = self.clips[path];
            music = LoadMusicStreamFromMemory(".wav", data, i32(len(data)));
            if not IsMusicValid(music) {
                raise ValueError("Cannot decode ambience: " + path);
            }
            music.looping = True;
            self.ambience[path] = EmitterAudio(music=music, data=data);
        } except Exception as error {
            print("Ambient audio unavailable:", path, str(error));
            self.unavailable.add(path);
            return;
        }
    }
    voice = self.ambience[path];
    if paused {
        if IsMusicStreamPlaying(voice.music) {
            PauseMusicStream(voice.music);
            voice.paused = True;
        }
        return;
    }
    SetMusicVolume(voice.music, f32(self.volume.number * current / 255.0));
    if voice.paused {
        ResumeMusicStream(voice.music);
        voice.paused = False;
    }
    if current > 0.0 and not IsMusicStreamPlaying(voice.music) {
        PlayMusicStream(voice.music);
    }
    UpdateMusicStream(voice.music);
}

impl Feedback.update(world: World, eye: Vec3, yaw: float, paused: bool = False) {
    library = self.library;
    if not self.ready or library is None {
        return;
    }
    self.update_streams();
    self.update_flights(world, eye, yaw, paused);
    speakers = [world ->:HasSpeaker:->][?:Speaker];
    for index in range(len(speakers)) {
        speaker = speakers[index];
        if index in self.missing {
            speaker.requests = 0;
            continue;
        }
        relative = speaker.origin.sub(eye);
        spatial = not speaker.global_sound and not speaker.activator_sound;
        gain = sound_falloff(self.game, relative.length(), speaker.attenuation, speaker.looping)
            if spatial
            else 1.0;
        if speaker.looping and (gain <= 0.0 or not speaker.audible) {
            speaker.requests = 0;
            if index in self.emitters {
                StopMusicStream(self.emitters[index].music);
                UnloadMusicStream(self.emitters[index].music);
                self.emitters.pop(index);
            }
            continue;
        }
        if index not in self.emitters {
            if paused or (not speaker.playing and speaker.requests == 0) {
                continue;
            }
            try {
                if speaker.path not in self.clips {
                    self.clips[speaker.path] = streamable_wav(self.read(speaker.path));
                }
                data = self.clips[speaker.path];
                music = LoadMusicStreamFromMemory(".wav", data, i32(len(data)));
                if not IsMusicValid(music) {
                    raise ValueError("Cannot decode speaker: " + speaker.path);
                }
                music.looping = speaker.looping;
                self.emitters[index] = EmitterAudio(music=music, data=data);
            } except Exception as error {
                print("Speaker audio unavailable:", speaker.path, str(error));
                self.missing.add(index);
                speaker.requests = 0;
                continue;
            }
        }
        voice = self.emitters[index];
        music = voice.music;
        if paused {
            if IsMusicStreamPlaying(music) {
                PauseMusicStream(music);
                voice.paused = True;
            }
            continue;
        }
        pan = right_from(yaw).dot(relative.normalized())
            if spatial and speaker.attenuation > 0.0
            else 0.0;
        SetMusicVolume(music, f32(self.volume.number * speaker.volume * gain));
        SetMusicPan(music, f32(max(-1.0, min(1.0, pan))));
        if voice.paused {
            ResumeMusicStream(music);
            voice.paused = False;
        }
        if speaker.looping {
            if speaker.playing and not IsMusicStreamPlaying(music) {
                PlayMusicStream(music);
            } elif not speaker.playing and IsMusicStreamPlaying(music) {
                StopMusicStream(music);
            }
            if speaker.requests > 0 {
                self.play_path(speaker.path, speaker.volume * gain, pan);
                speaker.requests = 0;
            }
        } elif speaker.requests > 0 {
            StopMusicStream(music);
            PlayMusicStream(music);
            speaker.requests = 0;
        }
        UpdateMusicStream(music);
    }
}

impl Feedback.loop_voice(path: str) -> EmitterAudio | None {
    library = self.library;
    if library is None or path in self.unavailable {
        return None;
    }
    try {
        if path not in self.clips {
            self.clips[path] = streamable_wav(self.read(path));
        }
        data = self.clips[path];
        music = LoadMusicStreamFromMemory(".wav", data, i32(len(data)));
        if not IsMusicValid(music) {
            raise ValueError("Cannot decode loop: " + path);
        }
        music.looping = True;
        return EmitterAudio(music=music, data=data);
    } except Exception as error {
        print("Looping sound unavailable:", path, str(error));
        self.unavailable.add(path);
    }
    return None;
}

impl Feedback.run_loop(voice: EmitterAudio, gain: float, pan: float, paused: bool) {
    music = voice.music;
    if paused {
        if IsMusicStreamPlaying(music) {
            PauseMusicStream(music);
            voice.paused = True;
        }
        return;
    }
    SetMusicVolume(music, f32(self.volume.number * max(0.0, min(1.0, gain))));
    SetMusicPan(music, f32(max(-1.0, min(1.0, pan))));
    if voice.paused {
        ResumeMusicStream(music);
        voice.paused = False;
    }
    if not IsMusicStreamPlaying(music) {
        PlayMusicStream(music);
    }
    UpdateMusicStream(music);
}

impl Feedback.client_loop(path: str, paused: bool = False) {
    if not self.ready {
        return;
    }
    if path != self.client_path {
        voice = self.client_voice;
        if voice is not None {
            StopMusicStream(voice.music);
            UnloadMusicStream(voice.music);
        }
        self.client_voice = self.loop_voice(path) if path else None;
        self.client_path = path;
    }
    voice = self.client_voice;
    if voice is not None {
        self.run_loop(voice, 1.0, 0.0, paused);
    }
}

impl Feedback.update_flights(world: World, eye: Vec3, yaw: float, paused: bool) {
    projectiles = [world ->:HasProjectile:->][?:Projectile] if self.missiles else [];
    kept: list[FlightAudio] = [];
    for flight in self.flights {
        alive = False;
        for projectile in projectiles {
            if projectile is flight.projectile {
                alive = True;
            }
        }
        if alive {
            kept.append(flight);
        } else {
            StopMusicStream(flight.voice.music);
            UnloadMusicStream(flight.voice.music);
        }
    }
    self.flights = kept;
    for projectile in projectiles {
        path = self.missiles.get(projectile.effect, "");
        if not path {
            continue;
        }
        found: FlightAudio | None = None;
        for flight in self.flights {
            if flight.projectile is projectile {
                found = flight;
            }
        }
        if found is None {
            if paused {
                continue;
            }
            voice = self.loop_voice(path);
            if voice is None {
                continue;
            }
            found = FlightAudio(projectile=projectile, voice=voice);
            self.flights.append(found);
        }
        relative = projectile.pos.sub(eye);
        gain = sound_falloff(self.game, relative.length(), 3.0, True);
        for unheard in self.silenced {
            if unheard is projectile {
                gain = 0.0;
            }
        }
        self.run_loop(found.voice, gain, right_from(yaw).dot(relative.normalized()), paused);
    }
}

impl Feedback.play_cd_track(track: int) {
    if not self.ready or (track == self.cd_track and self.cd is not None) {
        return;
    }
    self.stop_cd();
    self.cd_track = track;
    library = self.library;
    if track <= 0 or library is None {
        return;
    }
    for name in cd_track_names(track) {
        if name in self.unavailable or not self.exists(name) {
            continue;
        }
        try {
            data = self.read(name);
            kind = ".wav" if data[:4] == b"RIFF" else "." + name.split(".")[-1];
            music = LoadMusicStreamFromMemory(kind, data, i32(len(data)));
            if not IsMusicValid(music) {
                raise ValueError("Cannot decode music: " + name);
            }
            music.looping = True;
            self.cd = EmitterAudio(music=music, data=data);
            return;
        } except Exception as error {
            print("Music unavailable:", name, str(error));
            self.unavailable.add(name);
        }
    }
}

impl Feedback.stop_cd {
    voice = self.cd;
    if voice is not None {
        StopMusicStream(voice.music);
        UnloadMusicStream(voice.music);
    }
    self.cd = None;
    self.cd_track = 0;
}

impl Feedback.start_music(intro: str, loop: str = "", once: bool = False) {
    library = self.library;
    if not self.ready or library is None {
        return;
    }
    self.music.start(library, intro, loop, once);
    self.update_streams();
}

impl Feedback.stop_music {
    self.music.stop();
    self.music_channel.clear();
    self.stop_cd();
}

impl Feedback.cinematic_samples(rate: int, width: int, channels: int, data: bytes) {
    if self.ready {
        self.cinematic_channel.samples(rate, width, channels, data);
    }
}

impl Feedback.end_cinematic {
    self.cinematic_channel.clear();
}

impl Feedback.update_streams {
    library = self.library;
    if not self.ready or library is None {
        return;
    }
    self.music_channel.gain = self.music_volume.number
        * 2.0
        / 3.0
        * self.volume.number
        / Q3_DEFAULT_VOLUME;
    self.music.update(library, self.music_channel);
    self.music_channel.pump();
    self.cinematic_channel.gain = self.volume.number
        / (Q3_DEFAULT_VOLUME if self.game == "q3" else Q2_DEFAULT_VOLUME);
    self.cinematic_channel.pump();
    voice = self.cd;
    if voice is not None {
        self.run_loop(voice, 1.0 / Q2_DEFAULT_VOLUME, 0.0, False);
    }
}

impl Feedback.close {
    if not self.ready {
        return;
    }
    self.music.stop();
    self.music_channel.close();
    self.cinematic_channel.close();
    self.stop_cd();
    for flight in self.flights {
        UnloadMusicStream(flight.voice.music);
    }
    self.flights = [];
    held = self.client_voice;
    if held is not None {
        UnloadMusicStream(held.music);
    }
    self.client_voice = None;
    self.client_path = "";
    for voice in self.emitters.values() {
        UnloadMusicStream(voice.music);
    }
    self.emitters = {};
    self.missing = set();
    for voice in self.ambience.values() {
        UnloadMusicStream(voice.music);
    }
    self.ambience = {};
    self.ambient_levels = {};
    self.clips = {};
    catalog = self.catalog;
    library = self.library;
    if catalog is not None {
        catalog.close();
        self.catalog = None;
    } elif library is not None {
        library.close();
    }
    self.library = None;
    for sound in self.sounds {
        UnloadSound(sound);
    }
    self.sounds = [];
    for sound in self.named.values() {
        UnloadSound(sound);
    }
    self.named = {};
    self.unavailable = set();
    CloseAudioDevice();
    self.ready = False;
}
