import math;

import from vendor.raylib {
    def BeginBlendMode(mode: i32) -> None;
    def EndBlendMode -> None;
    def rlSetBlendFactors(src: i32, dst: i32, equation: i32) -> None;
}

glob PROP_MAP: list[list[int]] = [
    [0, 0, 8],
    [11, 122, 7],
    [154, 181, 14],
    [55, 122, 17],
    [79, 122, 18],
    [101, 122, 23],
    [153, 122, 18],
    [9, 93, 7],
    [207, 122, 8],
    [230, 122, 9],
    [177, 122, 18],
    [30, 152, 18],
    [85, 181, 7],
    [34, 93, 11],
    [110, 181, 6],
    [130, 152, 14],
    [22, 64, 17],
    [41, 64, 12],
    [58, 64, 17],
    [78, 64, 18],
    [98, 64, 19],
    [120, 64, 18],
    [141, 64, 18],
    [204, 64, 16],
    [162, 64, 17],
    [182, 64, 18],
    [59, 181, 7],
    [35, 181, 7],
    [203, 152, 14],
    [56, 93, 14],
    [228, 152, 14],
    [177, 181, 18],
    [28, 122, 22],
    [5, 4, 18],
    [27, 4, 18],
    [48, 4, 18],
    [69, 4, 17],
    [90, 4, 13],
    [106, 4, 13],
    [121, 4, 18],
    [143, 4, 17],
    [164, 4, 8],
    [175, 4, 16],
    [195, 4, 18],
    [216, 4, 12],
    [230, 4, 23],
    [6, 34, 18],
    [27, 34, 18],
    [48, 34, 18],
    [68, 34, 18],
    [90, 34, 17],
    [110, 34, 18],
    [130, 34, 14],
    [146, 34, 18],
    [166, 34, 19],
    [185, 34, 29],
    [215, 34, 18],
    [234, 34, 18],
    [5, 64, 14],
    [60, 152, 7],
    [106, 151, 13],
    [83, 152, 7],
    [128, 122, 17],
    [4, 152, 21],
    [134, 181, 5],
    [5, 4, 18],
    [27, 4, 18],
    [48, 4, 18],
    [69, 4, 17],
    [90, 4, 13],
    [106, 4, 13],
    [121, 4, 18],
    [143, 4, 17],
    [164, 4, 8],
    [175, 4, 16],
    [195, 4, 18],
    [216, 4, 12],
    [230, 4, 23],
    [6, 34, 18],
    [27, 34, 18],
    [48, 34, 18],
    [68, 34, 18],
    [90, 34, 17],
    [110, 34, 18],
    [130, 34, 14],
    [146, 34, 18],
    [166, 34, 19],
    [185, 34, 29],
    [215, 34, 18],
    [234, 34, 18],
    [5, 64, 14],
    [153, 152, 13],
    [11, 181, 5],
    [180, 152, 13],
    [79, 93, 17],
    [0, 0, -1],
];

glob PROP_GAP_WIDTH: int = 3,
     PROP_HEIGHT: int = 27;

glob MEDAL_NAMES: dict[str, str] = {
         "accuracy": "Accuracy",
         "impressive": "Impressive",
         "excellent": "Excellent",
         "gauntlet": "Gauntlet",
         "frags": "Frags",
         "perfect": "Perfect",
     },
     MEDAL_SOUNDS: dict[str, str] = {
         "accuracy": "sound/feedback/accuracy.wav",
         "impressive": "sound/feedback/impressive_a.wav",
         "excellent": "sound/feedback/excellent_a.wav",
         "gauntlet": "sound/feedback/gauntlet.wav",
         "frags": "sound/feedback/frags.wav",
         "perfect": "sound/feedback/perfect.wav",
     },
     MEDAL_SPOTS: list[int] = [144, 448, 88, 504, 32, 560];

glob AWARD_TIME: float = 2.0;
def prop_width(text: str) -> int;

obj BoardLine {
    has name: str,
        score: int,
        minutes: int,
        human: bool,
        rank: int = 0,
        tied: bool = False,
        skill: int = 0,
        icon: str = "",
        head: ModelRenderer | None = None,
        head_origin: Vec3 = Vec3(),
        excellent: int = 0,
        impressive: int = 0,
        gauntlet: int = 0;
}

obj Screen {
    has scale: float = 1.0,
        left: float = 0.0,
        width: int = 640,
        height: int = 480;

    def x(value: float) -> float;

    def y(value: float) -> float;

    def size(value: float) -> float;
}

def screen_for(width: int, height: int) -> Screen;
def fill(hud: HudRenderer, view: Screen, x: float, y: float, w: float, h: float, tint: list[int]);
def cell_text(
    hud: HudRenderer,
    view: Screen,
    text: str,
    x: float,
    y: float,
    w: float,
    h: float,
    tint: list[int],
    shadow: bool = True,
);

def cell_line(
    hud: HudRenderer,
    view: Screen,
    text: str,
    x: float,
    y: float,
    w: float,
    h: float,
    tint: list[int],
);
def prop_text(
    hud: HudRenderer,
    view: Screen,
    text: str,
    x: float,
    y: float,
    tint: list[int],
    align: str = "left",
    size: float = 1.0,
    shadow: bool = True,
);

def prop_line(
    hud: HudRenderer, view: Screen, text: str, x: float, y: float, tint: list[int], size: float
);
def right_aligned(value: int, digits: int) -> str;
def left_aligned(text: str, digits: int) -> str;
def place_tint(rank: int) -> list[int];
def rank_highlight(rank: int) -> list[int];
def draw_scoreboard(
    hud: HudRenderer,
    heads: HudModels | None,
    lines: list[BoardLine],
    killer: str,
    width: int,
    height: int,
    clock: float,
);

def draw_score_line(
    hud: HudRenderer,
    heads: HudModels | None,
    view: Screen,
    line: BoardLine,
    y: float,
    width: int,
    height: int,
    clock: float,
);

obj Postgame {
    has start: float = 0.0,
        board_start: float = 0.0,
        phase: int = 1,
        phase_start: float = 0.0,
        ignore_until: float = 0.0,
        medals: list[str] = [],
        amounts: list[int] = [],
        played: int = 0,
        places: list[str] = [],
        winner_sound: str = "",
        announced: bool = False,
        focus: int = 2,
        won: bool = False,
        tier: int = -1,
        last_tier: int = 0,
        scores: list[str] = [];
    def update(now: float) -> list[str];

    def enter(phase: int, now: float);
    def key(now: float, pressed: str) -> str;
}

def draw_loading_info(hud: HudRenderer, loading: str, lines: list[str], width: int, height: int);
def draw_postgame(hud: HudRenderer, board: Postgame, now: float, width: int, height: int);
def draw_medals(hud: HudRenderer, view: Screen, board: Postgame, shown: int);
def postgame_score_line(rank: int, tied: bool, name: str, score: int) -> str;
