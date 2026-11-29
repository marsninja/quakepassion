node Box(Widget) {
    has across: bool = False,
        pad: int = 0,
        gap: int = 0,
        fill: str = "",
        rim: str = "";

    def lays_across -> bool;

    def wanted(canvas: Canvas, across: bool) -> int;

    def place(canvas: Canvas);

    def draw(canvas: Canvas);

    def solid -> bool;
}

def theme_ink(canvas: Canvas, name: str) -> Ink;

node Spacer(Widget) {}

node Label(Widget) {
    has text: str = "",
        tone: str = "text",
        align: int = -1,
        pad: int = 0,
        small: bool = False;

    def wanted(canvas: Canvas, across: bool) -> int;

    def draw(canvas: Canvas);
}

node Header(Label) {
    def wanted(canvas: Canvas, across: bool) -> int;

    def draw(canvas: Canvas);

    def solid -> bool;
}

node PushButton(Widget) {
    has text: str = "",
        command: str = "",
        glyph: str = "",
        lit: bool = False,
        bold: bool = False;

    def asks -> str;

    def wanted(canvas: Canvas, across: bool) -> int;

    def draw(canvas: Canvas);

    def on(event: UiEvent, stage: Stage) -> bool;

    def solid -> bool;
}

def draw_glyph(canvas: Canvas, name: str, x: int, y: int, side: int, color: Ink);

node Check(Widget) {
    has text: str = "",
        command: str = "",
        on_now: bool = False;

    def asks -> str;

    def wanted(canvas: Canvas, across: bool) -> int;

    def draw(canvas: Canvas);

    def on(event: UiEvent, stage: Stage) -> bool;

    def solid -> bool;
}

node TextField(Widget) {
    has value: str = "",
        draft: str = "",
        command: str = "",
        ghost: str = "",
        live: bool = False,
        cursor: int = 0,
        anchor: int = 0,
        scroll: int = 0,
        editing: bool = False;

    def asks -> str;
    def show(text: str);

    def wanted(canvas: Canvas, across: bool) -> int;

    def text_now -> str;

    def draw(canvas: Canvas);
    def index_at(canvas: Canvas, x: int) -> int;
    def follow(canvas: Canvas);

    def commit(stage: Stage);

    def replace_selection(text: str);

    def changed(stage: Stage);

    def on(event: UiEvent, stage: Stage) -> bool;

    def key(event: UiEvent, stage: Stage) -> bool;

    def solid -> bool;

    def focusable -> bool;
}

node Scroll(Widget) {
    has offset: int = 0,
        tall: int = 0,
        grabbing: bool = False;

    def wanted(canvas: Canvas, across: bool) -> int;

    def reach -> int;

    def place(canvas: Canvas);

    def thumb(canvas: Canvas) -> Rect;

    def draw_over(canvas: Canvas);

    def on(event: UiEvent, stage: Stage) -> bool;

    def solid -> bool;
}

node Splitter(Widget) {
    has target: Widget | None = None,
        after: bool = False,
        low: int = 80,
        high: int = 1200;

    def wanted(canvas: Canvas, across: bool) -> int;

    def draw(canvas: Canvas);

    def on(event: UiEvent, stage: Stage) -> bool;

    def solid -> bool;
}

node Sash(Widget) {
    has command: str = "",
        wide: int = 3;

    def wanted(canvas: Canvas, across: bool) -> int;

    def draw(canvas: Canvas);

    def on(event: UiEvent, stage: Stage) -> bool;

    def solid -> bool;
}

obj TreeRow {
    has key: str,
        text: str,
        depth: int = 0,
        branch: bool = False,
        opened: bool = False,
        picked: bool = False,
        note: str = "",
        tone: str = "text",
        fixed: bool = False,
        carried: bool = False;
}

node TreeView(Widget) {
    has rows: list[TreeRow] = [],
        pick: str = "",
        toggle: str = "",
        open_command: str = "",
        drag: str = "",
        drop: str = "",
        carry_branches: bool = False,
        pending: str = "",
        offset: int = 0,
        grabbing: bool = False,
        hover_row: int = -1,
        row_height: int = 20;

    def asks -> str;

    def wanted(canvas: Canvas, across: bool) -> int;

    def reach -> int;
    def reveal(index: int);

    def row_at(y: int) -> int;

    def thumb(canvas: Canvas) -> Rect;

    def draw(canvas: Canvas);

    def on(event: UiEvent, stage: Stage) -> bool;
    def track(stage: Stage);

    def solid -> bool;
}

obj Tile {
    has key: str,
        text: str,
        picked: bool = False;
}

node Gallery(Widget) {
    has tiles: list[Tile] = [],
        pick: str = "",
        drag: str = "",
        offset: int = 0,
        tile: int = 72,
        gap: int = 6,
        grabbing: bool = False,
        hover_tile: int = -1;

    def asks -> str;

    def wanted(canvas: Canvas, across: bool) -> int;
    def pitch -> int;

    def columns -> int;

    def reach -> int;

    def tile_area(index: int) -> Rect;

    def tile_at(x: int, y: int) -> int;
    def reveal(index: int);

    def thumb(canvas: Canvas) -> Rect;

    def draw(canvas: Canvas);

    def on(event: UiEvent, stage: Stage) -> bool;
    def track(stage: Stage);

    def solid -> bool;
}

node Tabs(Widget) {
    has titles: list[str] = [],
        current: int = 0,
        command: str = "";

    def strip -> int;

    def place(canvas: Canvas);

    def title_area(canvas: Canvas, index: int) -> Rect;

    def draw(canvas: Canvas);

    def on(event: UiEvent, stage: Stage) -> bool;

    def solid -> bool;
}

obj MenuItem {
    has text: str = "",
        command: str = "",
        keys: str = "",
        rule: bool = False,
        ticked: bool = False,
        enabled: bool = True;
}

node MenuPopup(Widget) {
    has items: list[MenuItem] = [],
        hover_item: int = -1,
        starts: list[int] = [0],
        widths: list[int] = [];

    def line_height(item: MenuItem) -> int;
    def line_width(canvas: Canvas, item: MenuItem) -> int;
    def open_at(stage: Stage, x: int, y: int);
    def column(place: int) -> list[int];

    def item_at(x: int, y: int) -> int;

    def draw(canvas: Canvas);

    def on(event: UiEvent, stage: Stage) -> bool;
    def track(stage: Stage);

    def solid -> bool;
}

node MenuBar(Widget) {
    has titles: list[str] = [],
        menus: list[list[MenuItem]] = [],
        showing: int = -1,
        popup: MenuPopup | None = None;

    def wanted(canvas: Canvas, across: bool) -> int;

    def title_area(canvas: Canvas, index: int) -> Rect;

    def title_at(canvas: Canvas, x: int, y: int) -> int;

    def draw(canvas: Canvas);

    def show(stage: Stage, index: int);

    def hide(stage: Stage);
    def track(stage: Stage);

    def on(event: UiEvent, stage: Stage) -> bool;

    def solid -> bool;
}

node ViewArea(Widget) {
    has events: list[UiEvent] = [],
        plain: bool = False;

    def on(event: UiEvent, stage: Stage) -> bool;

    def take -> list[UiEvent];

    def draw(canvas: Canvas);

    def solid -> bool;

    def focusable -> bool;

    def tabbed -> bool;

    def flies -> bool;
}

obj GraphNode {
    has key: str,
        text: str,
        note: str = "",
        column: int = 0,
        row: int = 0,
        tone: str = "text",
        picked: bool = False;
}

obj GraphLink {
    has source: str,
        dest: str,
        tone: str = "good";
}

node GraphView(Widget) {
    has nodes: list[GraphNode] = [],
        links: list[GraphLink] = [],
        pick: str = "",
        open_command: str = "",
        link: str = "",
        empty: str = "",
        slide_x: int = 0,
        slide_y: int = 0,
        pitch_x: int = 200,
        pitch_y: int = 52,
        box_w: int = 156,
        box_h: int = 38,
        pulling: int = -1,
        pull_x: int = 0,
        pull_y: int = 0,
        sliding: bool = False,
        travelled: int = 0,
        hover_node: int = -1;

    def flies -> bool;

    def node_area(index: int) -> Rect;

    def node_at(x: int, y: int) -> int;

    def index_of(key: str) -> int;
    def reveal(index: int);

    def draw(canvas: Canvas);

    def on(event: UiEvent, stage: Stage) -> bool;
    def track(stage: Stage);

    def solid -> bool;
}

node Dropdown(Widget) {
    has text: str = "",
        labels: list[str] = [],
        commands: list[str] = [];

    def wanted(canvas: Canvas, across: bool) -> int;

    def draw(canvas: Canvas);

    def on(event: UiEvent, stage: Stage) -> bool;

    def solid -> bool;
}

node Swatch(Widget) {
    has red: float = 1.0,
        green: float = 1.0,
        blue: float = 1.0;

    def wanted(canvas: Canvas, across: bool) -> int;

    def draw(canvas: Canvas);
}

node Picture(Widget) {
    has key: str = "";

    def wanted(canvas: Canvas, across: bool) -> int;

    def draw(canvas: Canvas);
}

obj PaletteEntry {
    has command: str,
        usage: str = "",
        about: str = "";
}

def palette_score(typed: str, found: PaletteEntry) -> int;

node Palette(Widget) {
    has entries: list[PaletteEntry] = [],
        typed: str = "",
        lit: int = 0,
        rows: int = 12,
        prompt: str = "Type a command",
        choosing: bool = False;
    def matches -> list[PaletteEntry];

    def open_in(stage: Stage);

    def draw(canvas: Canvas);

    def on(event: UiEvent, stage: Stage) -> bool;

    def solid -> bool;

    def focusable -> bool;
}

def number_words(value: float) -> str;

node Slider(Widget) {
    has low: float = 0.0,
        high: float = 1.0,
        value: float = 0.0,
        step: float = 0.0,
        command: str = "",
        taken: float = 0.0;

    def asks -> str;

    def wanted(canvas: Canvas, across: bool) -> int;
    def fraction -> float;
    def follow(x: int);

    def draw(canvas: Canvas);

    def on(event: UiEvent, stage: Stage) -> bool;

    def solid -> bool;
}

node Spinner(Widget) {
    has value: float = 0.0,
        step: float = 1.0,
        low: float = -1000000.0,
        high: float = 1000000.0,
        command: str = "",
        text: str = "",
        from_x: int = 0,
        taken: float = 0.0;

    def asks -> str;

    def wanted(canvas: Canvas, across: bool) -> int;

    def draw(canvas: Canvas);

    def on(event: UiEvent, stage: Stage) -> bool;

    def solid -> bool;
}

node Radio(Widget) {
    has labels: list[str] = [],
        commands: list[str] = [],
        chosen: int = 0;

    def wanted(canvas: Canvas, across: bool) -> int;
    def part_at(x: int) -> int;

    def draw(canvas: Canvas);

    def on(event: UiEvent, stage: Stage) -> bool;

    def solid -> bool;
}

node VectorField(Widget) {
    has x: float = 0.0,
        y: float = 0.0,
        z: float = 0.0,
        step: float = 1.0,
        command: str = "",
        part: int = -1,
        from_x: int = 0,
        taken: float = 0.0;

    def asks -> str;

    def wanted(canvas: Canvas, across: bool) -> int;

    def number(index: int) -> float;

    def put(index: int, value: float);

    def draw(canvas: Canvas);

    def on(event: UiEvent, stage: Stage) -> bool;

    def solid -> bool;
}

node ColourBars(Widget) {
    has red: float = 1.0,
        green: float = 1.0,
        blue: float = 1.0,
        command: str = "",
        part: int = -1,
        taken: float = 0.0;

    def asks -> str;

    def wanted(canvas: Canvas, across: bool) -> int;

    def share(index: int) -> float;
    def bar(index: int) -> Rect;

    def follow(x: int);

    def draw(canvas: Canvas);

    def on(event: UiEvent, stage: Stage) -> bool;

    def solid -> bool;
}

node Floater(Widget) {
    has title: str = "",
        command: str = "",
        note: str = "",
        bar: int = 20,
        foot: int = 14,
        least_wide: int = 140,
        least_tall: int = 100,
        bounds: Rect = Rect(),
        covered: list[Rect] = [],
        taken: str = "";
    def cross -> Rect;
    def corner -> Rect;
    def inside -> Rect;

    def place(canvas: Canvas);

    def draw(canvas: Canvas);

    def draw_over(canvas: Canvas);
    def settle(stage: Stage);

    def on(event: UiEvent, stage: Stage) -> bool;

    def solid -> bool;
}
