import os;
import math;
def report_light(app: App);
def report_items(app: App);

with entry {
    game = os.environ.get("QP_LOOK_GAME", "passion");
    map_name = os.environ.get("QP_LOOK_MAP", "pfh-1");
    prefix = os.environ.get("QP_LOOK_PREFIX", "look");
    renderer = Renderer();
    renderer.open_window();
    app = App(world=World(), player=Player(), renderer=renderer, clock=Clock());
    app.host.overlay.assign("0");
    app.load_destination(game, map_name);
    if app.menu.opened {
        print("LOOK load failed: " + app.menu.message);
    }
    if os.environ.get("QP_LOOK_REPORT", "") {
        report_light(app);
        report_items(app);
    }
    eye = app.level.collision.eye_height;
    for (number, view) in enumerate(os.environ.get("QP_LOOK_AT", "").split(";")) {
        words = [float(word) for word in view.split()];
        if len(words) < 4 {
            continue;
        }
        app.player.pos = Vec3(x=words[0], y=words[1], z=words[2] + eye);
        app.player.yaw = math.radians(words[3]);
        app.player.pitch = math.radians(words[4]) if len(words) > 4 else 0.0;
        for frame in range(3) {
            app.render_frame();
        }
        name = prefix + "_" + str(number) + ".png";
        renderer.screenshot(name);
        print("LOOK " + name);
    }
}
