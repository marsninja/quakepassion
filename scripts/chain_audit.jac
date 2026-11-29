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

with entry {
    games = os.getenv("QP_AUDIT_GAMES", "q1,q2").split(",");
    only = [item for item in os.getenv("QP_AUDIT_MAPS", "").split(",") if item];
    verbose = os.getenv("QP_AUDIT_VERBOSE", "1") == "1";
    totals: dict[str, int] = {};
    unsupported: dict[str, int] = {};
    failures: list[str] = [];
    for game in games {
        menu = LevelMenu();
        menu.game = 0 if game == "q1" else 1;
        menu.scan();
        for name in menu.maps {
            if only and name not in only {
                continue;
            }
            try {
                row = audit_map(game, name);
            } except Exception as error {
                failures.append(game + "/" + name + ": " + str(error));
                print("AUDIT FAIL", game, name, str(error));
                continue;
            }
            print(
                "AUDIT",
                game,
                name,
                "exits",
                str(row.exits_loaded) + "/" + str(row.exits_lump),
                "movers",
                str(row.movers_loaded) + "/" + str(row.movers_lump),
                "triggers",
                str(row.triggers_loaded) + "/" + str(row.triggers_lump),
                "teleports",
                str(row.teleports_loaded) + "/" + str(row.teleports_lump),
                "trains",
                str(row.trains_loaded) + "/" + str(row.trains_lump),
                "disabled_signals",
                row.disabled_signals,
                "unresolved",
                sum(row.unsupported.values()),
            );
            if verbose {
                for line in row.lines {
                    print(line);
                }
            }
            for (key, value) in [
                ("exits_lump", row.exits_lump),
                ("exits_loaded", row.exits_loaded),
                ("movers_lump", row.movers_lump),
                ("movers_loaded", row.movers_loaded),
                ("triggers_lump", row.triggers_lump),
                ("triggers_loaded", row.triggers_loaded),
                ("teleports_lump", row.teleports_lump),
                ("teleports_loaded", row.teleports_loaded),
                ("trains_lump", row.trains_lump),
                ("trains_loaded", row.trains_loaded),
                ("disabled_signals", row.disabled_signals),
            ] {
                totals[game + " " + key] = totals.get(game + " " + key, 0) + value;
            }
            for (kind, count) in row.unsupported.items() {
                unsupported[game + " " + kind] = unsupported.get(game + " " + kind, 0) + count;
            }
        }
    }
    print("AUDIT TOTALS");
    for key in sorted(totals.keys()) {
        print("  ", key, totals[key]);
    }
    print("AUDIT UNRESOLVED TARGET CLASSES");
    for key in sorted(unsupported.keys()) {
        print("  ", key, unsupported[key]);
    }
    for failure in failures {
        print("AUDIT FAIL", failure);
    }
    assert not failures;
}
