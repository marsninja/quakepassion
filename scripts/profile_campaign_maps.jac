import os;

import from vendor.raylib {
    def GetTime -> f64;
}

glob PROFILE_DEFAULT_MAPS: str = "q1:e4m7,q1:e1m3,q1:e2m6,q2:bunk1,q2:train,q2:ware1,q2:ware2,q2:jail4,q2:boss1,q2:base1";

def:priv percentile(values: list[float], fraction: float) -> float;
def:priv profile_frames(app: App, frames: int) -> list[float];
def:priv profile_render(app: App, frames: int) -> float;
def:priv profile_systems(app: App, ticks: int) -> list[str];

def:priv roster(world: World) -> str;

with entry {
    frames = int(os.getenv("QP_PROFILE_FRAMES", "120"));
    ticks = int(os.getenv("QP_PROFILE_TICKS", "60"));
    renderer = Renderer();
    renderer.open_window();
    app = App(
        world=World(),
        player=Player(),
        renderer=renderer,
        clock=Clock(),
        save_path=".jac/profile-campaign-save.txt",
        smoke=True,
    );
    app.host.overlay.assign("0");
    for spec in os.getenv("QP_PROFILE_MAPS", PROFILE_DEFAULT_MAPS).split(",") {
        parts = spec.strip().split(":");
        game = parts[0];
        name = parts[1];
        app.smoke = True;
        app.load_destination(game, name);
        if not app.level.active or app.menu.opened {
            print("PROFILE FAIL", game, name, app.menu.message);
            app.menu.opened = False;
            continue;
        }
        if not app.audio.ready {
            app.audio.open(game, game_directory(game));
        }
        app.audio.volume.assign("0");
        app.smoke = False;
        app.walking = True;
        app.player.god_mode = True;
        app.skip_time = True;
        for mode in ["idle", "awake"] {
            if mode == "awake" {
                for enemy in [app.world ->:HasOpponent:->][?:Opponent] {
                    if enemy.health > 0
                        and not enemy.dormant
                        and enemy.pos.sub(app.player.pos).length() < 1500.0
                    {
                        enemy.alert = 8.0;
                        enemy.last_seen = app.player.pos.add(Vec3());
                        enemy.last_seen_height = app.level.collision.eye_height;
                    }
                }
            }
            for i in range(30) {
                app.step();
            }
            summary = roster(app.world);
            stats = profile_frames(app, frames);
            drawing = profile_render(app, 30);
            systems = profile_systems(app, ticks);
            print(
                "PROFILE",
                game + ":" + name,
                mode,
                "frame_ms median",
                round(stats[0], 2),
                "p90",
                round(stats[1], 2),
                "render",
                round(drawing, 2),
                "|",
                summary,
            );
            print("PROFILE", game + ":" + name, mode, "tick_ms", " ".join(systems));
        }
    }
    app.audio.close();
    app.models.close();
    app.effects.close();
    app.viewweapon.close();
    app.quake.close();
    renderer.close();
}
