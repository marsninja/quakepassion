import math;

obj FixtureRule {
    has model: str = "",
        skin: int = 0,
        effect: str = "",
        group: int = -1,
        frames: list[int] = [],
        rate: float = 10.0,
        sound: str = "",
        volume: float = 1.0,
        attenuation: float = 3.0,
        centered: bool = False;
}

def fixture_rule(game: str, fields: dict[str, str]) -> FixtureRule | None;

def populate_fixtures(world: World, level: Level, directory: str) -> int;
