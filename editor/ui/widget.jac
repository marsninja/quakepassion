edge Child: Widget --> Widget {}

edge Layer: Stage --> Widget {}

obj UiEvent {
    has kind: str,
        x: int = 0,
        y: int = 0,
        dx: int = 0,
        dy: int = 0,
        button: int = 0,
        wheel: float = 0.0,
        key: str = "",
        text: str = "",
        shift: bool = False,
        ctrl: bool = False,
        alt: bool = False;
}

node Widget {
    has name: str = "",
        area: Rect = Rect(),
        clip: Rect = Rect(),
        shown: bool = True,
        enabled: bool = True,
        size: int = 0,
        grow: int = 0,
        along: bool = False,
        hint: str = "",
        hovered: bool = False,
        held: bool = False,
        focused: bool = False,
        modal: bool = False,
        transient: bool = False;

    def kids -> list[Widget];

    def parent -> Widget | None;

    def adopt(kid: Widget) -> Widget;
    def lays_across -> bool;
    def fixed(across: bool) -> int;

    def orphan(kid: Widget);
    def clear;
    def find(name: str) -> Widget | None;
    def wanted(canvas: Canvas, across: bool) -> int;
    def place(canvas: Canvas);

    def draw(canvas: Canvas);
    def draw_over(canvas: Canvas);
    def on(event: UiEvent, stage: Stage) -> bool;
    def track(stage: Stage);
    def solid -> bool;
    def focusable -> bool;
    def tabbed -> bool;
    def flies -> bool;
    def asks -> str;
}

walker Arrange {
    has canvas: Canvas;

    can lay with Widget entry;
}

walker Paint {
    has canvas: Canvas,
        drawn: int = 0;

    can under with Widget entry;

    can over with Widget exit;
}

walker Pick {
    has x: int,
        y: int,
        found: Widget | None = None;

    can probe with Widget entry;
}

walker Deliver {
    has event: UiEvent,
        stage: Stage,
        taken: bool = False;

    can offer with Widget entry;
}

walker Focusables {
    has found: list[Widget] = [];

    can look with Widget entry;
}

walker FindWidget {
    has name: str,
        found: Widget | None = None;

    can look with Widget entry;
}

node Stage {
    has canvas: Canvas,
        width: int = 0,
        height: int = 0,
        hover: Widget | None = None,
        held: Widget | None = None,
        focus: Widget | None = None,
        commands: list[str] = [],
        loose_keys: list[str] = [],
        loose_text: str = "",
        input: UiInput = UiInput(),
        clock: float = 0.0,
        offered: str = "",
        offered_words: str = "",
        offered_x: int = 0,
        offered_y: int = 0,
        carrying: bool = False,
        rested: float = 0.0,
        flyovers: bool = True;
    def next_focus(back: bool = False) -> bool;
    def flyover -> str;
    def offer(what: str, words: str = "");

    def layers -> list[Widget];
    def open(layer: Widget);

    def close(layer: Widget);
    def dismiss;
    def emit(command: str);

    def take_commands -> list[str];
    def focus_on(widget: Widget | None);

    def release_hold;
    def hint -> str;
    def pick(x: int, y: int) -> Widget | None;

    def arrange;

    def send(target: Widget, event: UiEvent) -> bool;
    def frame(input: UiInput, width: int, height: int, dt: float);

    def pointer_event(kind: str, button: int) -> UiEvent;
    def paint -> int;
}
