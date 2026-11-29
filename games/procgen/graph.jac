obj Made {
    has field: Field | None = None,
        picture: Picture | None = None;
}

node Op {
    has kind: str,
        numbers: dict[str, float] = {},
        text: str = "",
        arity: int = 0,
        w: int = 64,
        h: int = 64,
        seed: int = 0,
        made: Made | None = None;

    def number(name: str, fallback: float) -> float;
    def words -> str;
}

edge Feeds: Op --> Op {
    has slot: int = 0;
}

walker Evaluate {
    has made_count: int = 0;

    can enter with Op entry;

    can leave with Op exit;
}

walker Sign {
    has parts: list[str] = [],
        seen: list[Op] = [];

    can enter with Op entry;

    can leave with Op exit;
}

obj Recipe {
    has seed: int = 0,
        w: int = 64,
        h: int = 64,
        count: int = 0,
        ops: list[Op] = [];
    def release;
    def op(kind: str, numbers: dict[str, float] = {}, inputs: list[Op] = [], text: str = "") -> Op;

    def evaluate(out: Op) -> Made;

    def field(out: Op) -> Field;

    def picture(out: Op) -> Picture;
}

def signature(out: Op) -> str;

def:priv field_in(inputs: list[Made], slot: int, w: int, h: int) -> Field;

def:priv picture_in(inputs: list[Made], slot: int, w: int, h: int) -> Picture;
def ramp_of(text: str) -> list[Rgb];
def make(op: Op, inputs: list[Made]) -> Made;
