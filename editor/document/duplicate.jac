node Images {
    has mark: str = "",
        sets: list[list[list[Side]]] = [];
}

edge Copies: Item --> Images {}

obj Regeneration {
    has scene: Scene,
        others: list[MapItem] = [],
        whole: dict[int, list[list[Side]]] = {},
        sets: dict[int, list[list[list[Side]]]] = {},
        made: int = 0,
        kept: int = 0;
}

walker Regenerate {
    has state: Regeneration;

    can start with Scene entry;

    can regenerate with Item entry;
}

def regenerate(scene: Scene, others: list[MapItem]) -> Regeneration;
def with_regenerated(scene: Scene, items: list[MapItem]) -> list[MapItem];
