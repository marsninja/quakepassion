impl draw_picture(renderer: Renderer, player: CinematicPlayer, path: str) {
    for attempt in range(2) {
        renderer.begin_screen();
        player.draw(renderer.width, renderer.height);
        renderer.end_frame();
    }
    renderer.screenshot(path);
}

impl run_frames(app: App, frames: int) {
    for frame in range(frames) {
        assert app.step();
    }
}

impl press_key(app: App) {
    app.scripted = Intent();
    run_frames(app, 1);
    app.scripted = Intent(fire=True);
    run_frames(app, 1);
    app.scripted = Intent();
}

impl film_flow(renderer: Renderer) {
    app = App(world=World(), player=Player(), renderer=renderer, clock=Clock(), smoke=True);
    app.host.overlay.assign("0");
    app.load_destination("q3", "q3dm0");
    app.smoke = False;
    app.walking = True;
    app.fixed_dt = 1.0 / 30.0;
    app.host.nextmap.assign("cinematic intro.RoQ");
    app.shell.add_text("cinematic idlogo.RoQ");
    run_frames(app, 20);
    assert app.cinematic.active and app.cinematic.name == "idlogo.RoQ", app.cinematic.name;
    assert app.cinematic.frame >= 19, str(app.cinematic.frame);
    renderer.screenshot(".jac/screenshots/films/flow_idlogo.png");
    press_key(app);
    assert app.cinematic.active and app.cinematic.name == "intro.RoQ", app.cinematic.name;
    assert app.host.nextmap.text == "";
    run_frames(app, 400);
    renderer.screenshot(".jac/screenshots/films/flow_intro.png");
    press_key(app);
    assert not app.cinematic.active and not app.menu.opened;
    print("FILM FLOW start-up: idlogo.RoQ -> intro.RoQ -> the level");
    contest = match_of(app.world);
    assert contest is not None;
    contest.warmup = 0.0;
    for score in [edge contest ->:Competes:->] {
        if score.human {
            score.frags = contest.fraglimit;
        }
    }
    contest.finished = True;
    app.arena_progress.load();
    app.arena_progress.record("q3dm0", 1);
    app.begin_podium(contest);
    board = app.postgame;
    assert board is not None
        and board.won
        and board.tier == 0, "the training arena completes tier 0";
    for phase in range(2) {
        app.postgame_clock += 60.0;
        run_frames(app, 1);
    }
    run_frames(app, 1);
    assert app.cinematic.active and app.cinematic.name == "tier1.RoQ", app.cinematic.name;
    assert "tier1" in app.host.videos.text and app.host.nextmap.text == "levelselect";
    run_frames(app, 150);
    renderer.screenshot(".jac/screenshots/films/flow_tier1.png");
    press_key(app);
    assert not app.cinematic.active and app.menu.opened, "the level menu follows a tier film";
    assert app.menu.maps[app.menu.selected] == "q3dm1", app.menu.maps[app.menu.selected];
    app.menu.opened = False;
    run_frames(app, 5);
    assert not app.cinematic.active, "a tier's film plays once";
    print(
        "FILM FLOW postgame: tier1.RoQ once, then the level menu on",
        app.menu.maps[app.menu.selected],
    );
    board.tier = board.last_tier;
    run_frames(app, 2);
    assert app.cinematic.active and app.cinematic.name == "end.RoQ", app.cinematic.name;
    film = app.cinematic.film;
    assert film is not None and film.holds;
    print("FILM FLOW final: end.RoQ, held at its end");
    press_key(app);
    assert not app.cinematic.active and app.menu.opened;
}
