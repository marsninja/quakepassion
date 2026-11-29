import from vendor.raylib {
    def rlLoadTexture(data: bytes, width: i32, height: i32, format: i32, mipmapCount: i32) -> u32;
    def rlUpdateTexture(
        id: u32, offsetX: i32, offsetY: i32, width: i32, height: i32, format: i32, data: bytes
    ) -> None;
    def rlUnloadTexture(id: u32) -> None;
    def rlTextureParameters(id: u32, param: i32, value: i32) -> None;
    def rlSetTexture(id: u32) -> None;
    def rlBegin(mode: i32) -> None;
    def rlEnd -> None;
    def rlTexCoord2f(x: f32, y: f32) -> None;
    def rlVertex2f(x: f32, y: f32) -> None;
    def rlColor4ub(r: u8, g: u8, b: u8, a: u8) -> None;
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
