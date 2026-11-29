obj FilmPicture {
    has pixels: bytes = b"",
        palette: bytes = b"",
        samples: bytes = b"",
        sound_rate: int = 0,
        sound_width: int = 0,
        sound_channels: int = 0;
}

obj Film {
    has width: int = 0,
        height: int = 0,
        frame_rate: int = 0,
        frame: int = 0,
        trails: bool = False,
        skip_after: float = 0.0,
        escape_skips: bool = False,
        holds: bool = False;
    def next_picture -> FilmPicture | None abst;
}
