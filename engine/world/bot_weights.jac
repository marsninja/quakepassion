glob INVENTORY_ARMOR: int = 1,
     INVENTORY_GAUNTLET: int = 4,
     INVENTORY_SHOTGUN: int = 5,
     INVENTORY_MACHINEGUN: int = 6,
     INVENTORY_GRENADELAUNCHER: int = 7,
     INVENTORY_ROCKETLAUNCHER: int = 8,
     INVENTORY_LIGHTNING: int = 9,
     INVENTORY_RAILGUN: int = 10,
     INVENTORY_PLASMAGUN: int = 11,
     INVENTORY_BFG10K: int = 13,
     INVENTORY_SHELLS: int = 18,
     INVENTORY_BULLETS: int = 19,
     INVENTORY_GRENADES: int = 20,
     INVENTORY_CELLS: int = 21,
     INVENTORY_LIGHTNINGAMMO: int = 22,
     INVENTORY_ROCKETS: int = 23,
     INVENTORY_SLUGS: int = 24,
     INVENTORY_BFGAMMO: int = 25,
     INVENTORY_HEALTH: int = 29,
     INVENTORY_TELEPORTER: int = 30,
     INVENTORY_MEDKIT: int = 31,
     INVENTORY_QUAD: int = 35,
     INVENTORY_ENVIRONMENTSUIT: int = 36,
     INVENTORY_HASTE: int = 37,
     INVENTORY_INVISIBILITY: int = 38,
     INVENTORY_REGEN: int = 39,
     INVENTORY_FLIGHT: int = 40,
     ENEMY_HORIZONTAL_DIST: int = 200,
     ENEMY_HEIGHT: int = 201;

glob BOT_INVENTORY_SIZE: int = 256;

glob INVENTORY_WEAPONS: dict[str, tuple[int, str, int]] = {
    "gauntlet": (INVENTORY_GAUNTLET, "", 0),
    "shotgun": (INVENTORY_SHOTGUN, "shells", INVENTORY_SHELLS),
    "machinegun": (INVENTORY_MACHINEGUN, "bullets", INVENTORY_BULLETS),
    "grenadelauncher": (INVENTORY_GRENADELAUNCHER, "grenades", INVENTORY_GRENADES),
    "rocketlauncher": (INVENTORY_ROCKETLAUNCHER, "rockets", INVENTORY_ROCKETS),
    "lightning": (INVENTORY_LIGHTNING, "lightning", INVENTORY_LIGHTNINGAMMO),
    "railgun": (INVENTORY_RAILGUN, "slugs", INVENTORY_SLUGS),
    "plasmagun": (INVENTORY_PLASMAGUN, "cells", INVENTORY_CELLS),
    "bfg": (INVENTORY_BFG10K, "bfg", INVENTORY_BFGAMMO),
};

glob INVENTORY_POWERUPS: dict[str, int] = {
    "quad": INVENTORY_QUAD,
    "battlesuit": INVENTORY_ENVIRONMENTSUIT,
    "haste": INVENTORY_HASTE,
    "invisibility": INVENTORY_INVISIBILITY,
    "regen": INVENTORY_REGEN,
    "flight": INVENTORY_FLIGHT,
};
def bot_inventory(bot: Actor) -> list[int];
def battle_inventory(
    inventory: list[int], bot: Actor, bot_height: float, enemy: Actor, enemy_height: float
);
def best_fight_weapon(weights: WeightConfig, numbers: dict[int, int], inventory: list[int]) -> int;
