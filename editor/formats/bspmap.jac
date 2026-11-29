def level_material(game: str, name: str) -> str;
def:priv solved(rows: list[list[float]]) -> list[float] | None;
def face_mapping(face: Face, width: int, height: int) -> Mapping | None;
def bsp_items(
    bsp: Bsp,
    entities: list[dict[str, str]],
    fallback: str = "blockout",
    sizes: dict[str, list[int]] = {},
) -> list[MapItem];
