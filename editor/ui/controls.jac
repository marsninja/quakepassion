node ComboList(Widget) {
    has rows: list[str] = [],
        lit: int = -1,
        first: int = 0,
        command: str = "";

    def row_high -> int;
    def most -> int;
    def fit(stage: Stage, field: Rect);

    def row_at(y: int) -> int;
    def step(count: int);

    def draw(canvas: Canvas);

    def on(event: UiEvent, stage: Stage) -> bool;
    def track(stage: Stage);

    def solid -> bool;
}

node Combo(TextField) {
    has choices: list[str] = [],
        chooser: ComboList | None = None,
        typed: bool = False;
    def listed(stage: Stage) -> ComboList | None;

    def shut(stage: Stage);
    def list_choices(stage: Stage);

    def draw(canvas: Canvas);

    def on(event: UiEvent, stage: Stage) -> bool;

    def key(event: UiEvent, stage: Stage) -> bool;
}

node TextArea(Widget) {
    has value: str = "",
        draft: str = "",
        command: str = "",
        ghost: str = "",
        rows: int = 3,
        numbered: bool = False,
        indents: bool = False,
        cursor: int = 0,
        anchor: int = 0,
        top: int = 0,
        editing: bool = False,
        starts: list[int] = [0],
        laid: str = "",
        laid_room: int = -1,
        aim: int = -1;

    def asks -> str;
    def show(text: str);

    def line_high(canvas: Canvas) -> int;

    def wanted(canvas: Canvas, across: bool) -> int;

    def text_now -> str;
    def gutter(canvas: Canvas) -> int;
    def words_left(canvas: Canvas) -> int;
    def rows_seen(canvas: Canvas) -> int;
    def lay(canvas: Canvas) -> str;
    def place_across(canvas: Canvas, text: str, row: int, across: int) -> int;
    def place_at(canvas: Canvas, x: int, y: int) -> int;
    def follow(canvas: Canvas);

    def draw(canvas: Canvas);

    def commit(stage: Stage);

    def replace_selection(text: str);

    def on(event: UiEvent, stage: Stage) -> bool;
    def climb(canvas: Canvas, down: bool);

    def key(event: UiEvent, stage: Stage) -> bool;

    def solid -> bool;

    def focusable -> bool;
}

node DockGrip(Widget) {
    has panel: str = "",
        text: str = "",
        heading: bool = False,
        dragging: bool = False,
        at_x: int = 0,
        at_y: int = 0;

    def wanted(canvas: Canvas, across: bool) -> int;

    def draw(canvas: Canvas);

    def on(event: UiEvent, stage: Stage) -> bool;

    def solid -> bool;
}

def dock_place(x: int, width: int) -> str;
