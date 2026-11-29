def row_place(area: int) -> Place;
def row_graph(count: int) -> LevelGraph;
def place_of(atlas: LevelGraph, area: int) -> Place;
def walk_to(a: Place, b: Place, must: bool = True);

def walk_both(a: Place, b: Place);
def fall_to(a: Place, b: Place);
def side_place(atlas: LevelGraph, area: int, beside: Place) -> Place;
def add_gate(atlas: LevelGraph, model: int, needs: list[str], barred: list[Place]) -> Gate;
def add_opener(
    atlas: LevelGraph,
    kind: str,
    token: str,
    places: list[Place],
    what: str = "",
    point: Vec3 | None = None,
) -> Opener;
def add_thing(
    atlas: LevelGraph, classname: str, place: Place, game: str = "q1", spawnflags: int = 0
) -> Thing;
