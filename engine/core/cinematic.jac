import from raylib {
    rlBegin,
    rlColor4ub,
    rlEnd,
    rlLoadTexture,
    rlSetTexture,
    rlTexCoord2f,
    rlTextureParameters,
    rlUnloadTexture,
    rlUpdateTexture,
    rlVertex2f,
}

glob HELD_FILMS: list[str] = ["end.roq", "demoend.roq"];
def open_film(name: str, data: bytes) -> Film;

obj CinematicPlayer {
    has name: str = "",
        active: bool = False,
        film: Film | None = None,
        width: int = 0,
        height: int = 0,
        pic: bytes = b"",
        pending: bytes = b"",
        palette: bytes = b"",
        frame: int = 0,
        elapsed: float = 0.0,
        idle: bool = False,
        texture: int = 0,
        texture_width: int = 0,
        texture_height: int = 0,
        stale: bool = False,
        armed: bool = False;
    def play(name: str, data: bytes, audio: Feedback);
    def show(name: str, data: bytes, audio: Feedback);
    def read(audio: Feedback) -> FilmPicture | None;
    def advance(dt: float, paused: bool, audio: Feedback) -> bool;
    def wants_skip(held: bool) -> bool;
    def escape_skips -> bool;
    def draw(width: int, height: int);

    def upload;

    def release;
    def stop(audio: Feedback);

    def close(audio: Feedback);
}
