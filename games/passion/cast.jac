import math;

glob TELEPORT_MATERIAL: str = "q1:e1m1/*teleport",
     BUTTON_MATERIAL: str = "q1:e1m1/+0basebtn";

obj Foe {
    has kind: str,
        source: str,
        role: str = "melee";
}

glob CAST_ROSTER: list[Foe] = [
    Foe(kind="monster_army", source="q1", role="ranged"),
    Foe(kind="monster_dog", source="q1"),
    Foe(kind="monster_knight", source="q1"),
    Foe(kind="monster_enforcer", source="q1", role="ranged"),
    Foe(kind="monster_wizard", source="q1", role="fly"),
    Foe(kind="monster_ogre", source="q1", role="ranged"),
    Foe(kind="monster_demon1", source="q1"),
    Foe(kind="monster_hell_knight", source="q1", role="ranged"),
    Foe(kind="monster_shalrath", source="q1", role="ranged"),
    Foe(kind="monster_shambler", source="q1", role="ranged"),
    Foe(kind="monster_soldier_light", source="q2", role="ranged"),
    Foe(kind="monster_soldier", source="q2", role="ranged"),
    Foe(kind="monster_soldier_ss", source="q2", role="ranged"),
    Foe(kind="monster_infantry", source="q2", role="ranged"),
    Foe(kind="monster_flyer", source="q2", role="fly"),
    Foe(kind="monster_parasite", source="q2"),
    Foe(kind="monster_gunner", source="q2", role="ranged"),
    Foe(kind="monster_chick", source="q2", role="ranged"),
    Foe(kind="monster_berserk", source="q2"),
    Foe(kind="monster_floater", source="q2", role="fly"),
    Foe(kind="monster_mutant", source="q2"),
    Foe(kind="monster_brain", source="q2"),
    Foe(kind="monster_gladiator", source="q2", role="ranged"),
    Foe(kind="monster_tank", source="q2", role="ranged"),
    Foe(kind="monster_tank_commander", source="q2", role="ranged"),
];

glob CAST_ARMS: dict[str, dict[str, int]] = {
    "q1": {
        "weapon_supershotgun": 2,
        "weapon_nailgun": 2,
        "weapon_supernailgun": 3,
        "weapon_grenadelauncher": 3,
        "weapon_rocketlauncher": 4,
        "weapon_lightning": 5,
    },
    "q2": {
        "weapon_shotgun": 1,
        "weapon_supershotgun": 2,
        "weapon_machinegun": 2,
        "weapon_chaingun": 3,
        "weapon_grenadelauncher": 3,
        "weapon_rocketlauncher": 4,
        "weapon_hyperblaster": 4,
        "weapon_railgun": 5,
        "weapon_bfg": 6,
    },
    "q3": {
        "weapon_shotgun": 2,
        "weapon_grenadelauncher": 3,
        "weapon_rocketlauncher": 4,
        "weapon_plasmagun": 4,
        "weapon_lightning": 4,
        "weapon_railgun": 5,
        "weapon_bfg": 6,
    },
};

glob CAST_HEALTH: dict[str, tuple[str, float]] = {
    "q1": ("item_health", 25.0),
    "q2": ("item_health_large", 25.0),
    "q3": ("item_health", 25.0),
};

glob CAST_ARMOR: dict[str, tuple[str, float]] = {
    "q1": ("item_armor1", 30.0),
    "q2": ("item_armor_combat", 30.0),
    "q3": ("item_armor_combat", 33.0),
};

glob CAST_AMMO: dict[str, dict[str, tuple[str, float]]] = {
    "q1": {
        "shells": ("item_shells", 20.0),
        "nails": ("item_spikes", 25.0),
        "rockets": ("item_rockets", 5.0),
        "cells": ("item_cells", 6.0),
    },
    "q2": {
        "shells": ("ammo_shells", 10.0),
        "bullets": ("ammo_bullets", 50.0),
        "grenades": ("ammo_grenades", 5.0),
        "rockets": ("ammo_rockets", 5.0),
        "cells": ("ammo_cells", 50.0),
        "slugs": ("ammo_slugs", 10.0),
    },
    "q3": {
        "shells": ("ammo_shells", 10.0),
        "bullets": ("ammo_bullets", 50.0),
        "grenades": ("ammo_grenades", 5.0),
        "rockets": ("ammo_rockets", 5.0),
        "cells": ("ammo_cells", 30.0),
        "slugs": ("ammo_slugs", 10.0),
        "lightning": ("ammo_lightning", 60.0),
    },
};

obj Casting {
    has items: list[MapItem] = [],
        solids: list[list[Side]] = [],
        exit_low: list[float] = [],
        exit_high: list[float] = [],
        start: list[float] = [],
        monsters: int = 0,
        doors: int = 0,
        notes: list[str] = [];

    def put(fields: dict[str, str]);

    def put_brushed(fields: dict[str, str], brushes: list[list[Side]]);
}

def origin_text(x: float, y: float, z: float) -> str;
def gate_name(model: int) -> str;
def key_item(token: str) -> list[str];
def ground_game(made: Sculpting, ground: Ground) -> str;
def ground_id(ground: Ground) -> int;
def cast_level(atlas: LevelGraph, made: Sculpting, dice: Stream) -> Casting;
def cast_start(atlas: LevelGraph, made: Sculpting, casting: Casting, taken: dict[int, bool]);
def rock_over(casting: Casting, made: Sculpting, low: Vec3, high: Vec3);
def cast_gates(atlas: LevelGraph, made: Sculpting, casting: Casting) -> dict[tuple[int, int], bool];
def areas_without(atlas: LevelGraph, token: str) -> dict[int, bool];
def opener_ground(
    made: Sculpting,
    opener: Opener,
    gated: dict[tuple[int, int], bool],
    before_areas: dict[int, bool],
) -> Ground | None;
def cast_openers(
    atlas: LevelGraph,
    made: Sculpting,
    casting: Casting,
    taken: dict[int, bool],
    gated: dict[tuple[int, int], bool],
    dice: Stream,
);
def cast_teleporters(atlas: LevelGraph, made: Sculpting, casting: Casting, taken: dict[int, bool]);
def cast_jump_pads(atlas: LevelGraph, made: Sculpting, casting: Casting, taken: dict[int, bool]);
def standing_grounds(
    made: Sculpting, gated: dict[tuple[int, int], bool], taken: dict[int, bool]
) -> list[Ground];
def spread_pick(
    pool: list[Ground], chosen: list[Ground], taken: dict[int, bool], dice: Stream
) -> Ground | None;
def cast_population(
    atlas: LevelGraph,
    made: Sculpting,
    casting: Casting,
    taken: dict[int, bool],
    gated: dict[tuple[int, int], bool],
    dice: Stream,
) -> int;
def cast_exit(atlas: LevelGraph, made: Sculpting, casting: Casting, foes: int);
