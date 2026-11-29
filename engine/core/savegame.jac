import math;
import os;

glob POWERUP_KINDS: list[str] = [
    "quad",
    "invulnerability",
    "invisibility",
    "suit",
    "breather",
    "silencer",
    "battlesuit",
    "haste",
    "regen",
    "flight",
    "megahealth",
    "vitality",
    "power_screen",
    "power_shield",
];

def numbers(values: list[float]) -> str;

def values(line: str, count: int) -> list[float];

def snapshot(world: World, level: Level, player: Player, combat: CombatState) -> str;

def restore(world: World, level: Level, player: Player, combat: CombatState, data: str);

def write_save(path: str, data: str);

def read_save(path: str) -> str;
