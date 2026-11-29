node Families {}

node Family {
    has key: str,
        words: list[str] = [],
        weight: float = 1.0;
}

edge Kin: Families --> Family {}

walker ChooseFamily {
    has name: str,
        best: str = "",
        score: float = 0.0;

    can start with Families entry;

    can weigh with Family entry;
}

def families_of(table: list[tuple[str, list[str]]]) -> Families;
def choose_family(families: Families, name: str) -> str;
