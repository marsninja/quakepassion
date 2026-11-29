walker Teardown {
    has roots: list[Node] = [],
        seen: set[Node] = set(),
        doomed: list[Node] = [];

    can gather with Node entry;
}

def destroy_graph(start: Node, roots: list[Node]) -> int;
def level_roots(level: Level) -> list[Node];
def collision_roots(collision: CollisionMap) -> list[Node];
