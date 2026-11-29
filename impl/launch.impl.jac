impl launch_app(stuffed: list[str]) -> App {
    world = World();
    level = Level();
    passion_run: Run | None = None;
    shell = Shell();
    shell.boot();
    host = HostCvars();
    host.skill = shell.register(host.skill);
    host.generated = shell.register(host.generated);
    try {
        shell.execute_text(Preferences().settings_text());
    } except Exception as error {
        shell.print("Settings: " + str(error));
    }
    if os.getenv("QP_GENERATED", "") != "" {
        host.generated.assign(os.getenv("QP_GENERATED", "0"));
    }
    skill = host.skill.integer;
    if os.getenv("QP_GRAYBOX", "") == "" {
        game = os.getenv("QP_GAME", "q1");
        pack_id = os.getenv("QP_PACK", "");
        if pack_id != "" {
            game = play_pack(pack_id);
            if game == "" {
                print(
                    "quakepassion: QP_PACK names no content pack: " + repr(pack_id), file=sys.stderr
                );
                sys.exit(2);
            }
        }
        if game not in ["q1", "q2", "q3", "passion"] {
            print(
                "quakepassion: QP_GAME must be q1, q2, q3 or passion, not " + repr(game),
                file=sys.stderr,
            );
            sys.exit(2);
        }
        map_name = "q3dm1" if game == "q3" else ("base1" if game == "q2" else "e1m1");
        if pack_id != "" and pack_id != game {
            map_name = pack_start_map(pack_id);
        }
        if game == "passion" {
            map_name = "v4-" + os.getenv("QP_SEED", "1");
        }
        opened = os.getenv("QP_MAP", map_name);
        arrival = "";
        if "$" in opened {
            arrival = opened.split("$", 1)[1];
            opened = opened.split("$", 1)[0];
        }
        set_generated(host.generated.on());
        if host.generated.on() {
            for record in ensure_generated(game) {
                print("quakepassion: generated " + record.words());
            }
        }
        played = skill if game == "q3" else min(3, skill);
        try {
            if game == "passion" {
                run = run_of_level(None, opened, game_directory(game));
                forge = run.forge_for(opened);
                forge.complete();
                run.opening = forge;
                passion_run = run;
                level = open_level(world, game_directory(game), opened, game, played, forged=forge);
            } else {
                level = open_level(world, game_directory(game), opened, game, played);
            }
            player = spawn_player(level, arrival);
        } except Exception as error {
            if not saved_entities(game, opened) {
                raise error;
            }
            print(
                "quakepassion: the saved entities for "
                    + opened
                    + " do not load ("
                    + str(error)
                    + "); playing the map as shipped. Fix or delete "
                    + override_path(game, opened),
                file=sys.stderr,
            );
            world = World();
            level = open_level(world, game_directory(game), opened, game, played, entities="");
            player = spawn_player(level);
        }
    } else {
        player = build_arena(world);
    }
    app = App(
        world=world,
        level=level,
        player=player,
        renderer=Renderer(),
        clock=Clock(),
        smoke=(os.getenv("QP_SMOKE", "") != ""),
        shell=shell,
        host=host,
        passion_run=passion_run,
    );
    studio = attach_studio(app);
    for tool in studio_tools() {
        studio.add_tool(tool);
    }
    app.stuffed = command_line_text(stuffed);
    if os.getenv("QP_EDIT", "") != "" {
        app.stuffed = "edit\n" + app.stuffed;
    }
    if os.getenv("QP_FAST", "") not in ["", "0"] {
        app.drawless = True;
        app.fixed_dt = 1.0 / 60.0;
    }
    if os.getenv("QP_AUTOPLAY", "") != "" {
        app.stuffed = app.stuffed + "\nautoplay";
    }
    if os.getenv("QP_GRAYBOX", "") == ""
        and os.getenv("QP_GAME", "q1") == "q2"
        and os.getenv("QP_MAP", "") == ""
        and os.getenv("QP_PACK", "") == ""
    {
        app.opening = "*ntro.cin+base1";
    }
    if os.getenv("QP_GRAYBOX", "") == ""
        and os.getenv("QP_GAME", "q1") == "q3"
        and os.getenv("QP_MAP", "") == ""
        and os.getenv("QP_PACK", "") == ""
    {
        app.opening = "idlogo.RoQ";
    }
    capture = os.getenv("QP_CAPTURE", "");
    if ":" in capture {
        app.capture_frame = int(capture.split(":", 1)[0]);
        app.capture_path = capture.split(":", 1)[1];
    }
    if os.getenv("QP_WALK", "1") != "0" and not app.smoke {
        app.toggle_movement();
    }
    return app;
}
