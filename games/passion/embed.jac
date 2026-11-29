import math;

glob EMBED_BLOCK: float = 64.0,
     EMBED_GAP: int = 4,
     EMBED_SEARCH: int = 250000;

obj Piece {
    has number: int,
        areas: list[int] = [],
        low: Vec3 = Vec3(),
        high: Vec3 = Vec3(),
        shift: Vec3 = Vec3(),
        turns: int = 0;

    def middle -> Vec3;
    def placed(point: Vec3) -> Vec3;
}

obj Joint {
    has tail: int,
        head: int,
        start: Vec3,
        finish: Vec3,
        from_area: int,
        to_area: int,
        gate: int = 0;
}

def split_pieces(atlas: LevelGraph) -> dict[int, int];
def pieces_of(atlas: LevelGraph, owner: dict[int, int]) -> tuple[list[Piece], list[Joint]];
def piece_blocks(
    atlas_places: list[Place], piece: Piece, margin: int
) -> dict[tuple[int, int], bool];
def spread(atlas: LevelGraph, pieces: list[Piece], dice: Stream);
def place_pieces(atlas: LevelGraph, owner: dict[int, int], pieces: list[Piece]);
def nearest_piece(pieces: list[Piece], point: Vec3) -> Piece;
def taken_blocks(atlas: LevelGraph, margin: int) -> dict[tuple[int, int], list[int]];
def clears(floors: list[int], z: int) -> bool;
def heap_push(heap: list[list[int]], item: list[int]);
def heap_pop(heap: list[list[int]]) -> list[int];
def route_passage(
    start: Vec3, finish: Vec3, taken: dict[tuple[int, int], list[int]]
) -> list[list[int]];
def lay_passage(
    atlas: LevelGraph, path: list[list[int]], tail: Place, head: Place, stage: int
) -> int;
def cut_joints(atlas: LevelGraph, owner: dict[int, int]);
def reembed(atlas: LevelGraph, dice: Stream, why: list[str]) -> LevelGraph | None;
def splice(atlas: LevelGraph, donor: LevelGraph, dice: Stream, why: list[str]) -> LevelGraph | None;
