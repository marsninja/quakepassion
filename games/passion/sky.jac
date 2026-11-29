def:priv material_of(name: str) -> str;
def sky_material(name: str, catalog: AssetCatalog) -> bool;
def:priv chosen_material(
    level: Level, surfaces: list[int], fields: dict[str, str], catalog: AssetCatalog
) -> str;
def:priv quake_layers(level: Level, surfaces: list[int], material: str) -> int;
def:priv box_fields(fields: dict[str, str], catalog: AssetCatalog) -> dict[str, str];
def raise_sky(level: Level, catalog: AssetCatalog);
