def place_at(places: list[Place], point: Vec3) -> Place | None;
def surely_near(by_area: dict[int, Place], source: Place, target: Place, depth: int) -> bool;
def lost_moves(
    essence: LevelGraph, level: LevelGraph, made: Sculpting, limit: int = 12
) -> list[str];
