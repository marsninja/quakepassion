def:priv work_number(value: float) -> str;

def:priv work_spots(points: list[Vec3]) -> str;
def:priv work_name(name: str) -> str;
def work_text(doc: ModelDoc) -> str;

def:priv work_floats(words: list[str]) -> list[float];

def:priv work_ints(words: list[str]) -> list[int];

def:priv work_points(numbers: list[float]) -> list[Vec3];
def doc_from_work(text: str) -> ModelDoc | None;
