import from raylib {
    AudioStream,
    CloseAudioDevice,
    InitAudioDevice,
    IsAudioDeviceReady,
    IsMusicStreamPlaying,
    IsMusicValid,
    LoadMusicStreamFromMemory,
    LoadSoundFromWave,
    LoadWaveFromMemory,
    Music,
    PauseMusicStream,
    PlayMusicStream,
    PlaySound,
    ResumeMusicStream,
    SetMusicPan,
    SetMusicVolume,
    SetSoundPan,
    SetSoundPitch,
    SetSoundVolume,
    Sound,
    StopMusicStream,
    UnloadMusicStream,
    UnloadSound,
    UnloadWave,
    UpdateMusicStream,
    Wave,
}

glob Q2_DEFAULT_VOLUME: float = 0.7,
     Q3_DEFAULT_VOLUME: float = 0.8;
def sound_falloff(game: str, distance: float, attenuation: float, looping: bool) -> float;

obj EmitterAudio {
    has music: Music,
        data: bytes,
        paused: bool = False;
}

obj FlightAudio {
    has projectile: Projectile,
        voice: EmitterAudio;
}

def named_game(path: str) -> str;
def unnamed(path: str) -> str;
def q2_client_sound(player: Player, state: CombatState) -> str;

def q2_weapon_hum(state: CombatState, key: str) -> str;

obj Feedback {
    has ready: bool = False,
        sounds: list[Sound] = [],
        volume: Cvar = Cvar(
            name="volume",
            reset_text="0.25",
            kind="float",
            low=0.0,
            high=1.0,
            flags=CVAR_ARCHIVE,
            aliases=["s_volume"],
            description="sound effects volume",
        ),
        library: AssetLibrary | None = None,
        catalog: AssetCatalog | None = None,
        emitters: dict[int, EmitterAudio] = {},
        missing: set[int] = set(),
        named: dict[str, Sound] = {},
        unavailable: set[str] = set(),
        clips: dict[str, bytes] = {},
        ambience: dict[str, EmitterAudio] = {},
        ambient_levels: dict[str, float] = {},
        game: str = "",
        missiles: dict[str, str] = {},
        flights: list[FlightAudio] = [],
        silenced: list[Projectile] = [],
        client_voice: EmitterAudio | None = None,
        client_path: str = "",
        cd: EmitterAudio | None = None,
        cd_track: int = 0,
        music_volume: Cvar = Cvar(
            name="bgmvolume",
            reset_text="0.25",
            kind="float",
            low=0.0,
            high=1.0,
            flags=CVAR_ARCHIVE,
            aliases=["s_musicvolume"],
            description="music volume",
        ),
        music: BackgroundTrack = BackgroundTrack(),
        music_channel: RawStream = RawStream(),
        cinematic_channel: RawStream = RawStream();

    def declare(shell: Shell);

    def open(game: str, directory: str, weapons: list[str] = [], missiles: dict[str, str] = {});
    def read(path: str) -> bytes;

    def exists(path: str) -> bool;

    def archive_of(path: str) -> AssetLibrary | None;

    def play(kind: int, gain: float = 1.0);
    def play_path(path: str, gain: float = 1.0, pan: float = 0.0);
    def ambient(path: str, level: int, dt: float, paused: bool = False);

    def update(world: World, eye: Vec3, yaw: float, paused: bool = False);
    def loop_voice(path: str) -> EmitterAudio | None;
    def run_loop(voice: EmitterAudio, gain: float, pan: float, paused: bool);
    def client_loop(path: str, paused: bool = False);
    def update_flights(world: World, eye: Vec3, yaw: float, paused: bool);
    def play_cd_track(track: int);

    def stop_cd;
    def start_music(intro: str, loop: str = "", once: bool = False);

    def stop_music;
    def cinematic_samples(rate: int, width: int, channels: int, data: bytes);
    def end_cinematic;
    def update_streams;

    def close;
}
