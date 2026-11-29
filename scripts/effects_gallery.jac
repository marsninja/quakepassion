import math;

glob GALLERY_MAPS: list[str] = ["q1:e1m1", "q2:base1", "q3:q3dm1"];
def pose_effects(app: App, game: str);
def pose_marks(app: App);

with entry {
    renderer = Renderer();
    renderer.open_window();
    app = App(world=World(), player=Player(), renderer=renderer, clock=Clock(), smoke=True);
    app.host.overlay.assign("0");
    for spec in GALLERY_MAPS {
        game = spec.split(":")[0];
        name = spec.split(":")[1];
        app.smoke = True;
        app.load_destination(game, name);
        app.smoke = False;
        app.walking = True;
        app.player.god_mode = True;
        contest = match_of(app.world);
        if contest is not None {
            contest.warmup = 0.0;
        }
        for i in range(30) {
            app.step();
        }
        pose_effects(app, game);
        app.render_frame();
        app.render_frame();
        renderer.screenshot("effects_" + game + ".png");
        if game == "q3" {
            pose_marks(app);
            app.render_frame();
            app.render_frame();
            renderer.screenshot("effects_q3_marks.png");
            app.effects.cvars.old_rail.assign("0");
            app.render_frame();
            app.render_frame();
            renderer.screenshot("effects_q3_spiral.png");
            app.effects.cvars.old_rail.assign("1");
        }
    }
    renderer.close();
}
