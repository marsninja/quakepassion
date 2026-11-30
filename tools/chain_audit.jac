import os;

glob AUDIT_MOVERS: list[str] = [
         "func_door",
         "func_button",
         "func_plat",
         "func_door_rotating",
         "func_water",
     ],
     AUDIT_TRIGGERS: list[str] = ["trigger_once", "trigger_multiple", "trigger_onlyregistered"];

glob AUDIT_PLACES: list[str] = [
    "turret_driver",
    "trigger_teleport",
    "misc_teleporter",
    "func_train",
    "misc_viper",
    "misc_strogg_ship",
    "misc_teleporttrain",
    "target_laser",
];

obj AuditRow {
    has game: str,
        name: str,
        exits_lump: int = 0,
        exits_loaded: int = 0,
        movers_lump: int = 0,
        movers_loaded: int = 0,
        triggers_lump: int = 0,
        triggers_loaded: int = 0,
        teleports_lump: int = 0,
        teleports_loaded: int = 0,
        trains_lump: int = 0,
        trains_loaded: int = 0,
        disabled_signals: int = 0,
        lines: list[str] = [],
        unsupported: dict[str, int] = {};
}

def audit_map(game: str, name: str) -> AuditRow;

def run_chains(args: list[str]);
