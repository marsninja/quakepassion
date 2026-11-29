obj MapPatch {
    has width: int = 0,
        height: int = 0,
        points: list[Vec3] = [],
        material: str = "",
        places: list[float] = [];
}

obj MapItem {
    has fields: dict[str, str] = {},
        brushes: list[list[Side]] = [],
        patches: list[MapPatch] = [];
}

obj MapFile {
    has items: list[MapItem] = [],
        form: str = "classic",
        skipped: int = 0;
}

def map_tokens(text: str) -> list[str];

obj MapCursor {
    has tokens: list[str],
        at: int = 0;

    def more -> bool;

    def peek -> str;

    def take -> str;

    def expect(word: str);

    def number -> float;

    def point -> Vec3;
    def skip_block;
}

def read_side(cursor: MapCursor, found: MapFile) -> Side | None;
def map_number(word: str) -> bool;
def read_map(text: str, sizes: dict[str, list[int]] = {}) -> MapFile;
def read_patch(cursor: MapCursor, sizes: dict[str, list[int]] = {}) -> MapPatch | None;
def read_primitive(cursor: MapCursor, sizes: dict[str, list[int]] = {}) -> list[Side];
def map_decimal(value: float) -> str;
def:priv map_fine(value: float) -> str;

def:priv map_point(point: Vec3) -> str;
def side_points(side: Side, outline: list[Vec3]) -> list[Vec3];
def map_materials(items: list[MapItem]) -> list[str];
def:priv patch_lines(patch: MapPatch, size: list[int]) -> list[str];
def write_map(
    items: list[MapItem],
    form: str = "valve",
    quake2: bool = False,
    comments: bool = True,
    whole: bool = False,
    sizes: dict[str, list[int]] = {},
) -> str;
def map_renamed(items: list[MapItem], names: dict[str, str]) -> list[MapItem];
