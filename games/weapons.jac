def weapon_rules(game: str) -> list[WeaponRule];

glob PASSION_ROLES: list[tuple[str, str, int]] = [
    ("q1", "axe", 1),
    ("q3", "gauntlet", 1),
    ("q2", "blaster", 2),
    ("q2", "machinegun", 2),
    ("q3", "machinegun", 2),
    ("q1", "shotgun", 3),
    ("q2", "shotgun", 3),
    ("q3", "shotgun", 3),
    ("q1", "supershotgun", 3),
    ("q2", "supershotgun", 3),
    ("q1", "nailgun", 4),
    ("q1", "supernailgun", 4),
    ("q2", "chaingun", 4),
    ("q1", "grenadelauncher", 5),
    ("q2", "grenadelauncher", 5),
    ("q3", "grenadelauncher", 5),
    ("q2", "handgrenade", 5),
    ("q1", "rocketlauncher", 6),
    ("q2", "rocketlauncher", 6),
    ("q3", "rocketlauncher", 6),
    ("q1", "lightning", 7),
    ("q3", "lightning", 7),
    ("q2", "hyperblaster", 7),
    ("q3", "plasmagun", 7),
    ("q2", "railgun", 8),
    ("q3", "railgun", 8),
    ("q2", "bfg", 9),
    ("q3", "bfg", 9),
];

glob PASSION_AMMO_CAPS: dict[str, int] = {
    "shells": 100,
    "nails": 200,
    "bullets": 200,
    "grenades": 50,
    "rockets": 100,
    "cells": 200,
    "slugs": 50,
    "lightning": 200,
    "bfg": 100,
};
def passion_arsenal -> list[WeaponRule];
def lead_game(sources: list[str]) -> str;

obj PassionKit {
    has weapons: list[str] = [],
        held: int = 0,
        ammo: str = "",
        rounds: int = 0;
}

def passion_start(lead: str) -> PassionKit;

def game_weapon_rules(game: str) -> list[WeaponRule];

def equip_player(
    player: Player, state: CombatState, game: str, fresh: bool = True, lead: str = "q1"
);
def fire_sound(rule: WeaponRule) -> str;
def weapon_sounds(game: str) -> list[str];
def missile_sounds(game: str) -> dict[str, str];
def weapon_effects(game: str) -> list[EffectRule];

def game_effects(game: str) -> list[EffectRule];
