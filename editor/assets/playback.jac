def frame_after(frame: int, first: int, last: int, count: int, loops: bool = True) -> int;
def edges_between(
    first: list[list[Vec3]], second: list[list[Vec3]], share: float
) -> list[list[Vec3]];
def facing_edges(model: AnimatedModel, frame: int, eye: Vec3) -> list[list[Vec3]];
def box_corners(low: Vec3, high: Vec3) -> list[Vec3];
def box_mesh(low: Vec3, high: Vec3) -> Mesh;

glob SEQUENCES: list[str] = [
    "death1",
    "dead1",
    "death2",
    "dead2",
    "death3",
    "dead3",
    "gesture",
    "attack",
    "attack2",
    "drop",
    "raise",
    "stand",
    "stand2",
    "walkcr",
    "walk",
    "run",
    "back",
    "swim",
    "jump",
    "land",
    "jumpb",
    "landb",
    "idle",
    "idlecr",
    "turn",
];
def sequence_range(rows: list[list[float]], number: int, legs: bool) -> list[float] | None;
def share_stepped(share: float, between: int) -> float;
def box_round(points: list[Vec3]) -> list[Vec3];
