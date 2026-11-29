import os;
def override_folder -> str;
def override_path(game: str, name: str) -> str;
def saved_entities(game: str, name: str) -> str;
def open_built(world: World, name: str, built: Bsp, skill: int = 1) -> Level;
def made_sky(level: Level, directory: str, forged: Forge | None) -> Level;
def open_level(
    world: World,
    directory: str,
    name: str,
    game: str,
    skill: int = 1,
    subdivisions: float = 4.0,
    entities: str | None = None,
    built: Bsp | None = None,
    forged: Forge | None = None,
) -> Level;
