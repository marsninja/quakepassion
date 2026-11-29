import math;

glob DUPLICATOR_KEYS: list[str] = [
    "_copies",
    "_offset",
    "_turn",
    "_pivot",
    "_mirror",
    "_axis",
    "_grow",
    "_at",
    "_path",
    "_materials",
    "_each",
    "_tile",
];
def:priv mirror_axes(fields: dict[str, str]) -> list[str];
def:priv copies_asked(fields: dict[str, str]) -> int;
def duplicates(fields: dict[str, str]) -> bool;
def:priv brushes_middle(brushes: list[list[Side]]) -> Vec3;
def:priv placed(
    brushes: list[list[Side]], pivot: Vec3, yaw: float, delta: Vec3
) -> list[list[Side]];
def path_spots(corners: list[Vec3], tile: float) -> list[list[float]];
def:priv named_items(others: list[MapItem], name: str) -> list[MapItem];
def image_sets(
    fields: dict[str, str], brushes: list[list[Side]], others: list[MapItem]
) -> list[list[list[Side]]];
def image_brushes(fields: dict[str, str], brushes: list[list[Side]]) -> list[list[Side]];
def counted_name(name: str, more: int) -> str;
def with_images(
    items: list[MapItem], found: dict[int, list[list[list[Side]]]] = {}
) -> list[MapItem];

glob DIGGER_KEY: str = "_digger";
def digs(fields: dict[str, str]) -> bool;
def with_holes(items: list[MapItem]) -> list[MapItem];

glob MAKER_KEYS: list[str] = ["_hollow", "_walls", "_arch"];
def:priv maker_numbers(fields: dict[str, str], key: str) -> list[float];
def makes(fields: dict[str, str]) -> bool;
def made_brushes(fields: dict[str, str], sides: list[Side]) -> list[list[Side]];
def with_makers(items: list[MapItem]) -> list[MapItem];
def map_box(items: list[MapItem]) -> list[Vec3] | None;
def map_shifted(items: list[MapItem], delta: Vec3) -> list[MapItem];
def prefab_overridden(items: list[MapItem], fields: dict[str, str]) -> list[MapItem];
def with_prefabs(items: list[MapItem], inner: dict[str, list[MapItem]]) -> list[MapItem];
def prefab_change(fields: dict[str, str]) -> Linear | None;
def prefab_turns(fields: dict[str, str]) -> list[float];
def prefab_yaw(fields: dict[str, str]) -> float;
def map_remapped(
    items: list[MapItem], pivot: Vec3, change: Linear, yaw: float = 0.0
) -> list[MapItem];
def prefab_placed(held: list[MapItem], fields: dict[str, str]) -> list[MapItem];
def with_patches(items: list[MapItem]) -> list[MapItem];
