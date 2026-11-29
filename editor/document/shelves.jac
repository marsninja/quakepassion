obj ShelfRow {
    has key: str,
        text: str,
        depth: int = 1,
        folder: bool = False,
        opened: bool = False,
        count: int = 0;
}

def shelf_name(name: str) -> str;
def shelf_moved(name: str, folder: str) -> str;
def:priv shelf_count(names: list[str], folder: str) -> int;
def:priv shelf_under(
    names: list[str],
    folder: str,
    level: int,
    lead: str,
    heading: str,
    opened: dict[str, bool],
    rows: list[ShelfRow],
);
def shelf_rows(
    names: list[str], lead: str, heading: str, opened: dict[str, bool], depth: int = 1
) -> list[ShelfRow];
def folders_and_files(names: list[str], folder: str) -> tuple[list[str], list[str]];
