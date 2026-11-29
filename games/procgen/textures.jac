import math;

obj Paint {
    has picture: Picture,
        glow: list[float] = [];
}

obj Variation {
    has w: int,
        h: int,
        seed: int,
        group: int = 0,
        frame: int = 0,
        frames: int = 1,
        colouring: int = 0,
        words: list[str] = [],
        game: str = "q1",
        recipes: list[Recipe] = [];

    def recipe -> Recipe;
    def release;
    def pick(count: int, label: str) -> int;
    def amount(label: str, low: float, high: float) -> float;
    def fit(span: int, size: float) -> int;
}

obj FamilyBook {
    has shelf: Families | None = None;

    def families -> Families;
    def matched(name: str) -> str;
    def choose(name: str) -> str;
}

glob _book: FamilyBook = FamilyBook();

def family_of(name: str) -> str;
def colourings(family: str) -> list[str];
def:priv ramp_for(family: str, v: Variation) -> str;
def:priv weathered(r: Recipe, picture: Op, height: Op, v: Variation, amount: float) -> Op;

def:priv brick_paint(
    v: Variation, rows_size: float, cols_size: float, mortar: float, family: str
) -> Paint;

def:priv rock_paint(v: Variation, family: str, count_size: float) -> Paint;

def:priv ground_paint(v: Variation, family: str) -> Paint;

def:priv metal_paint(v: Variation, family: str, rivets: bool) -> Paint;

def:priv grate_paint(v: Variation, family: str) -> Paint;
def:priv lamps(r: Recipe, v: Variation, size: float, radius: float, phase: int) -> Op;

def:priv tech_paint(v: Variation, family: str) -> Paint;

def:priv wood_paint(v: Variation, family: str, crate: bool) -> Paint;

def:priv light_paint(v: Variation, family: str) -> Paint;

def:priv button_paint(v: Variation, family: str, pressed: bool) -> Paint;

def:priv rune_paint(v: Variation, family: str) -> Paint;

def:priv flesh_paint(v: Variation, family: str) -> Paint;

def:priv tile_paint(v: Variation, family: str) -> Paint;

def:priv trim_paint(v: Variation, family: str) -> Paint;

def:priv door_paint(v: Variation, family: str) -> Paint;

def:priv glass_paint(v: Variation, family: str) -> Paint;
def:priv liquid_paint(v: Variation, family: str) -> Paint;
def:priv sky_paint(v: Variation, family: str) -> Paint;

def:priv blank_paint(v: Variation, family: str) -> Paint;
def paint(family: str, v: Variation) -> Paint;
def animation_of(name: str) -> tuple[str, int];
def texture_family(name: str, game: str) -> str;
def paint_named(name: str, w: int, h: int, game: str, family_hint: str = "") -> Paint;
def paint_role(path: str, w: int, h: int, role: str) -> Paint;
def q3_set(stem: str) -> str;

def:priv paint_role_with(v: Variation, path: str, stem: str, w: int, h: int, role: str) -> Paint;
def fixture_of(stem: str) -> str;
def:priv fixture_glow(fixture: str, w: int, h: int) -> Paint;
def:priv glow_paint(v: Variation, stem: str) -> Paint;

def:priv ramp_of_text(text: str) -> list[Rgb];
