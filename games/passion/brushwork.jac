def shell_brushes(mass: Massing, spaces: dict[int, Space]) -> list[list[Side]];
def shell_brush_steps(
    mass: Massing, spaces: dict[int, Space], found: list[list[Side]]
) -> Iterator[str];
def side_sees_air(mass: Massing, box: CellBox, side: int) -> bool;
def lamp_item(lamp: Lamp3) -> MapItem;
def map_items(
    mass: Massing, spaces: list[Space], dressing: Dressing, extra: list[MapItem], message: str = ""
) -> list[MapItem];
def sky_kit(spaces: list[Space]) -> Kit | None;
def map_item_steps(
    mass: Massing,
    spaces: list[Space],
    dressing: Dressing,
    extra: list[MapItem],
    message: str,
    items: list[MapItem],
) -> Iterator[str];
def start_item(space: Space) -> MapItem;
