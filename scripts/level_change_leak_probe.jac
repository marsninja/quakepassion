import os;

import from vendor.raylib {
    def GetTime -> f64;
}

with entry {
    renderer = Renderer();
    renderer.open_window();
    app = App(world=World(), player=Player(), renderer=renderer, clock=Clock(), smoke=True);
    app.host.overlay.assign("0");
    frames = int(os.getenv("QP_FRAMES", "240"));
    specs = os.getenv("QP_MAPS", "q2:base1,q2:base1,q2:base1,q2:base1,q2:base1").split(",");
    load = 0;
    for spec in specs {
        parts = spec.split(":");
        game = parts[0];
        name = parts[1];
        start = float(GetTime());
        app.smoke = True;
        app.load_destination(game, name);
        assert not app.menu.opened, app.menu.message;
        load_ms = (float(GetTime()) - start) * 1000.0;
        if not app.audio.ready {
            app.audio.open(game, game_directory(game));
        }
        app.audio.volume.assign("0");
        app.smoke = False;
        app.walking = True;
        app.player.god_mode = True;
        app.skip_time = True;
        times: list[float] = [];
        for i in range(frames) {
            t = float(GetTime());
            app.step();
            times.append((float(GetTime()) - t) * 1000.0);
        }
        ordered = sorted(times);
        load += 1;
        print(
            "LOAD",
            load,
            game,
            name,
            "load_ms",
            round(load_ms, 1),
            "median_ms",
            round(ordered[len(ordered) // 2], 2),
            "p95_ms",
            round(ordered[(len(ordered) * 95) // 100], 2),
        );
    }
    renderer.close();
}
