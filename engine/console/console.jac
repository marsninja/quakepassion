import from vendor.raylib {
    def GetTime -> f64;
    def BeginBlendMode(mode: i32) -> None;
    def EndBlendMode -> None;
    def GetClipboardText -> str;
}

glob CONSOLE_COLORS: list[list[int]] = [
    [0, 0, 0, 255],
    [255, 0, 0, 255],
    [0, 255, 0, 255],
    [255, 255, 0, 255],
    [0, 0, 255, 255],
    [0, 255, 255, 255],
    [255, 0, 255, 255],
    [255, 255, 255, 255],
];

obj ConsoleCvars {
    has speed: Cvar = Cvar(
            name="scr_conspeed",
            reset_text="3",
            kind="float",
            low=0.1,
            high=100.0,
            aliases=["con_conspeed"],
            flags=CVAR_ARCHIVE,
            description="console drop speed, screens per second",
        ),
        notify_time: Cvar = Cvar(
            name="con_notifytime",
            reset_text="3",
            kind="float",
            low=0.0,
            high=60.0,
            flags=CVAR_ARCHIVE,
            description="seconds printed lines stay at the top of the view",
        );
}

obj Console {
    has cvars: ConsoleCvars = ConsoleCvars(),
        active: bool = False,
        frac: float = 0.0,
        line: str = "",
        cursor: int = 0,
        history: list[str] = [],
        history_line: int = 0,
        scroll: int = 0,
        columns: int = 78;

    def declare(shell: Shell);
    def toggle;
    def advance(dt: float);

    def shown -> bool;
    def key(shell: Shell, name: str, ctrl: bool, shift: bool) -> bool;
    def type_text(text: str);
    def submit(shell: Shell);
    def complete(shell: Shell);
    def draw(hud: HudRenderer, log: ConsoleLog, game: str, width: int, height: int);
    def draw_plain(log: ConsoleLog, width: int, lines: int);
}

def console_rows(lines: list[str], columns: int) -> list[str];
def console_visible(text: str) -> str;
def:priv console_cut(text: str, columns: int) -> int;
def:priv console_text(
    hud: HudRenderer, text: str, x: float, y: float, cw: float, ch: float, big: bool
);
