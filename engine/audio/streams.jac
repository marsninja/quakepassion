import from raylib {
    IsAudioStreamPlaying,
    IsAudioStreamProcessed,
    IsAudioStreamValid,
    LoadAudioStream,
    PlayAudioStream,
    AudioStream as RawAudioStream,
    SetAudioStreamBufferSizeDefault,
    SetAudioStreamVolume,
    StopAudioStream,
    UnloadAudioStream,
    UpdateAudioStream,
}

obj RawStream {
    has stream: RawAudioStream | None = None,
        rate: int = 0,
        width: int = 0,
        channels: int = 0,
        block: int = 0,
        queue: bytes = b"",
        gain: float = 1.0;
    def samples(rate: int, width: int, channels: int, data: bytes);
    def queued_frames -> int;
    def pump(drain: bool = False);
    def clear;

    def close;
}

def music_path(name: str) -> str;

obj LevelMusic {
    has intro: str = "",
        loop: str = "",
        cd_track: int = 0;
}

def level_music(bsp: Bsp) -> LevelMusic;
def cd_track_names(track: int) -> list[str];

obj BackgroundTrack {
    has name: str = "",
        loop: str = "",
        data: bytes = b"",
        pcm: WavPcm = WavPcm(),
        position: int = 0,
        playing: bool = False,
        warned: set[str] = set();
    def start(library: AssetLibrary, intro: str, loop: str = "", once: bool = False);
    def stop;
    def update(library: AssetLibrary, channel: RawStream, ahead: float = 0.2);
}
