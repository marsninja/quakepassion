import os;
def shoot(app: App, game: str, following: str, name: str, black: bool = False);

with entry {
    os.makedirs(".jac/screenshots/loading", exist_ok=True);
    renderer = Renderer();
    renderer.open_window();
    app = App(world=World(), player=Player(), renderer=renderer, clock=Clock(), smoke=True);
    app.host.overlay.assign("0");
    for (game, first, following) in [
        ("q1", "e1m1", "e1m2"),
        ("q2", "base1", "base2"),
        ("q3", "q3dm1", "q3dm7"),
    ] {
        app.smoke = True;
        app.load_destination(game, first);
        assert app.level.name == first;
        if game == "q3" {
            app.audio.close();
            app.audio.open("q3", game_directory("q3"));
            app.audio.volume.assign("0");
        }
        app.smoke = False;
        app.walking = True;
        app.host.overlay.assign("0");
        for frame in range(3) {
            app.render_frame();
        }
        assert app.hud.ready, game;
        assert game == "q3" or app.hud.has_pic("loading"), game;
        shoot(app, game, following, game + "_loading.png");
        if game == "q2" {
            shoot(app, game, following, "q2_loading_after_film.png", True);
        }
        if game == "q3" {
            assert app.hud.has_pic("levelshot") and app.hud.has_pic("levelshot_detail");
            shoot(app, game, "no_such_arena", "q3_loading_unknown.png");
            assert not app.hud.has_pic("levelshot") and app.hud.has_pic("unknownmap");
        }
    }
    renderer.close();
    print("LOADING SCREEN SMOKE PASSED");
}
