import os;
import math;
import time;

glob BENCH_DEFAULT: str = "q1:e1m1,q1:e4m7,q2:base1,q2:bunk1,q2:train,q3:q3dm1,q3:q3dm7,q3:q3dm11,q3:q3dm12,q3:q3tourney2";
def median_of(values: list[float]) -> float;
def combat_effects(app: App, game: str, i: int);

with entry {
    renderer = Renderer();
    renderer.open_window();
    app = App(world=World(), player=Player(), renderer=renderer, clock=Clock(), smoke=True);
    app.host.overlay.assign("0");
    frames = int(os.getenv("QP_BENCH_FRAMES", "600"));
    shots = os.getenv("QP_BENCH_SHOTS", "") != "";
    combat = os.getenv("QP_BENCH_COMBAT", "") != "";
    specs = os.getenv("QP_BENCH_MAPS", BENCH_DEFAULT).split(",");
    opened: list[str] = [];
    for spec in specs {
        game = spec.split(":")[0];
        name = spec.split(":")[1];
        app.smoke = True;
        app.load_destination(game, name);
        if game not in opened {
            app.audio.close();
            app.audio.open(game, game_directory(game));
            opened.append(game);
        }
        app.audio.volume.assign("0");
        app.smoke = False;
        app.walking = True;
        app.fixed_dt = float(os.getenv("QP_BENCH_DT", "0"));
        app.player.god_mode = True;
        contest = match_of(app.world);
        if contest is not None {
            contest.warmup = 0.0;
        }
        start_yaw = app.player.yaw;
        for i in range(60) {
            app.step();
        }
        times: list[float] = [];
        stages: dict[str, list[float]] = {
            "visible": [],
            "portal": [],
            "world": [],
            "models": [],
            "effects": [],
            "weapon": [],
            "hud": [],
            "present": [],
        };
        gathered = 0;
        shared = 0;
        samples = 0;
        for i in range(frames) {
            app.player.yaw = start_yaw + 2.0 * math.pi * float(i) / float(frames);
            app.player.pitch = 0.0;
            if combat {
                combat_effects(app, game, i);
            }
            started = time.time();
            app.step();
            times.append((time.time() - started) * 1000.0);
            if i % max(1, frames // 8) == 0 {
                draws = (app.world spawn GatherModels(seconds=app.simulation_time)).draws;
                kinds: dict[str, int] = {};
                for draw in draws {
                    kinds[draw.resource.name + "|" + draw.shader] = 1;
                }
                gathered += len(draws);
                shared += len(draws) - len(kinds);
                samples += 1;
            }
            if shots and i % (frames // 4) == 0 {
                renderer.screenshot("bench_" + name + "_" + str(i // (frames // 4)) + ".png");
            }
            r = app.render_times;
            stages["visible"].append(r.visible);
            stages["portal"].append(r.portal);
            stages["world"].append(r.world);
            stages["models"].append(r.models);
            stages["effects"].append(r.effects);
            stages["weapon"].append(r.weapon);
            stages["hud"].append(r.hud);
            stages["present"].append(r.present);
        }
        ordered = sorted(times);
        median = ordered[len(ordered) // 2];
        p95 = ordered[(len(ordered) * 95) // 100];
        parts = [key + "=" + str(round(median_of(values), 2)) for (key, values) in stages.items()];
        print(
            "BENCH",
            game + ":" + name,
            "fps",
            round(1000.0 / max(median, 0.001), 1),
            "median_ms",
            round(median, 2),
            "p95_ms",
            round(p95, 2),
            "|",
            " ".join(parts),
            "| model draws",
            round(float(gathered) / float(max(1, samples)), 1),
            "sharing a model",
            round(float(shared) / float(max(1, samples)), 1),
        );
    }
    renderer.close();
}
