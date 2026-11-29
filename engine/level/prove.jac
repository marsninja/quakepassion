obj Proof {
    has finishes: bool = False,
        states: int = 0,
        softlocks: int = 0,
        traps: list[str] = [],
        tokens: list[str] = [],
        required: list[str] = [],
        route: list[int] = [],
        holdings: list[int] = [],
        notes: list[str] = [];
}

obj Search {
    has count: int = 0,
        tokens: list[str] = [],
        sure: list[list[list[int]]] = [],
        maybe: list[list[list[int]]] = [],
        ways: list[list[Move]] = [],
        gives: list[int] = [],
        gives_if: list[list[list[int]]] = [],
        deadly: list[bool] = [],
        live: list[bool] = [],
        starts: list[int] = [],
        exits: list[int] = [],
        exit_bit: int = 0,
        exit_wants: list[int] = [];
    def give(area: int, held: int) -> int;
    def out_with(area: int, held: int) -> bool;
}

def search_of(atlas: LevelGraph, leave_out: list[str] = []) -> Search;
def bits_of(mask: int) -> int;
def prove(atlas: LevelGraph, leave_out: list[str] = []) -> Proof;
def reach_states(view: Search, first: int, span: int) -> dict[int, bool];
def good_states(view: Search, seen: dict[int, bool], span: int) -> dict[int, bool];
def sure_route(view: Search, first: int, span: int, proof: Proof);
def explain_proof(atlas: LevelGraph, proof: Proof) -> list[str];
def prove_level(atlas: LevelGraph, required: bool = True) -> Proof;
def mark_stages(atlas: LevelGraph);
def prune_traps(atlas: LevelGraph, rounds: int = 4) -> int;
