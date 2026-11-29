import os;

with entry {
    only = os.getenv("QP_SWEEP_GAMES", "q1,q2,q3").split(",");
    only_packs = [id for id in os.getenv("QP_SWEEP_PACKS", "").split(",") if id];
    renderer = Renderer();
    renderer.open_window();
    app = App(
        world=World(),
        player=Player(),
        renderer=renderer,
        clock=Clock(),
        save_path=".jac/map-sweep-save.txt",
        smoke=True,
    );
    failures: list[str] = [];
    total = 0;
    os.makedirs(".jac/screenshots/sweep", exist_ok=True);
    for index in range(3) {
        menu = LevelMenu();
        menu.game = index;
        game = menu.games[index];
        if game not in only {
            continue;
        }
        menu.scan();
        for pack_index in range(len(menu.packs)) {
            label = menu.packs[pack_index];
            if only_packs and label not in only_packs {
                continue;
            }
            menu.choose_pack(pack_index);
            play_pack(label);
            for name in menu.maps {
                total += 1;
                try {
                    app.load_destination(game, name);
                    if not app.level.active or app.menu.opened {
                        failures.append(label + "/" + name + ": " + app.menu.message);
                        print("SWEEP FAIL", label, name, app.menu.message);
                        app.menu.opened = False;
                        continue;
                    }
                    app.player.god_mode = True;
                    for tick in range(240) {
                        app.physics_clock.accumulator = app.physics_clock.tick_rate;
                        app.skip_time = True;
                        app.step();
                    }
                    monsters = [enemy for enemy in [app.world ->:HasOpponent:->][?:Opponent]];
                    alive = len([enemy for enemy in monsters if enemy.health > 0]);
                    renderer.screenshot(
                        ".jac/screenshots/sweep/" + label + "_" + name.replace("/", "_") + ".png"
                    );
                    print(
                        "SWEEP OK",
                        label,
                        name,
                        "faces",
                        app.last_drawn,
                        "opponents",
                        len(monsters),
                        "alive",
                        alive,
                    );
                } except Exception as error {
                    failures.append(
                        label + "/" + name + ": " + type(error).__name__ + ": " + str(error)
                    );
                    print("SWEEP FAIL", label, name, type(error).__name__, str(error));
                    app.menu.opened = False;
                }
            }
        }
    }
    renderer.close();
    print("SWEEP", total, "maps", len(failures), "failures");
    for failure in failures {
        print("  ", failure);
    }
    assert not failures;
}
