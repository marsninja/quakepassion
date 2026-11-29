def q1_foe(dice: Stream, weights: dict[str, float]) -> str;
def q1_palette(light: list[str], heavy: list[str], danger: float) -> dict[str, float];

obj FoeMix {
    has light: list[str],
        strong: list[str],
        heavy_light: list[str] | None = None,
        heavy_strong: list[str] | None = None,
        scale: float = 1.0,
        heavy_scale: float | None = None,
        flying: str = "",
        flying_other: str = "",
        flying_odds: float = 0.0;
    def pick(dice: Stream, danger: float, heavy: bool = False, flying: bool = False) -> str;
    def squad(dice: Stream, danger: float, count: int, heavy: bool = False) -> list[str];
}

glob Q2_HEALTH: str = "item_health_large",
     Q2_AMMO: list[str] = [
         "ammo_shells",
         "ammo_bullets",
         "ammo_grenades",
         "ammo_rockets",
         "ammo_cells",
     ],
     Q2_ARMOR: str = "item_armor_jacket";
def q2_foe(dice: Stream, danger: float, heavy: bool = False, flying: bool = False) -> str;
