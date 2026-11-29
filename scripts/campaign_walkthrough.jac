import os;
import math;
import time;
def volume_center(volume: CollisionMap) -> Vec3 | None;
def trigger_reaching(world: World, goal: Signal) -> TouchTrigger | None;
def settle(app: App, frames: int) -> list[float];
def follow(app: App, game: str, name: str, spot: str, which: int, frames: int) -> str;

with entry {
    renderer = Renderer();
    renderer.open_window();
    app = App(world=World(), player=Player(), renderer=renderer, clock=Clock(), smoke=True);
    app.host.overlay.assign("0");
    app.fixed_dt = float(os.getenv("QP_WALK_DT", str(1.0 / 60.0)));
    games = os.getenv("QP_WALK_GAMES", "q1,q2").split(",");
    problems: list[str] = [];
    for game in games {
        start = "start" if game == "q1" else "base1";
        queue: list[str] = [start];
        only = os.getenv("QP_WALK_ONLY", "");
        if only {
            queue = [spec.split(":")[1] for spec in only.split(",") if spec.split(":")[0] == game];
        }
        spawns: dict[str, str] = {start: ""};
        visited: list[str] = [];
        app.load_destination(game, start);
        if not app.audio.ready {
            app.audio.open(game, game_directory(game));
        }
        app.audio.volume.assign("0");
        app.smoke = False;
        app.walking = True;
        while queue {
            name = queue.pop(0);
            if name in visited {
                continue;
            }
            visited.append(name);
            try {
                app.load_destination(game, name, spawns.get(name, ""));
            } except Exception as error {
                problems.append(game + " " + name + ": load failed: " + str(error));
                print("WALK", game, name, "LOAD FAILED", error);
                continue;
            }
            if app.level.name != name {
                problems.append(game + " " + name + ": did not load");
                continue;
            }
            app.player.god_mode = True;
            app.skip_time = True;
            start_pos = app.player.pos.add(Vec3());
            stuck = app.level.collision.trace(
                start_pos.sub(Vec3(z=app.level.collision.eye_height)),
                start_pos.sub(Vec3(z=app.level.collision.eye_height)),
            ).start_solid;
            times = settle(app, 240);
            ordered = sorted(times);
            median = ordered[len(ordered) // 2];
            worst = ordered[-1];
            exits = [app.world ->:HasExit:->][?:LevelExit];
            destinations = [portal.destination for portal in exits];
            print(
                "WALK",
                game,
                name,
                "exits",
                len(exits),
                "median ms",
                round(median, 1),
                "worst ms",
                round(worst, 1),
                "start stuck",
                stuck,
                "alive",
                app.player.health > 0,
            );
            if stuck {
                problems.append(game + " " + name + ": player start is inside solid");
            }
            if median > 50.0 {
                problems.append(
                    game + " " + name + ": median frame " + str(round(median, 1)) + " ms"
                );
            }
            if not exits and name not in ["end", "boss2"] {
                problems.append(game + " " + name + ": no exits");
            }
            tried: list[str] = [];
            for which in range(len(exits)) {
                destination = destinations[which];
                if destination in tried {
                    continue;
                }
                tried.append(destination);
                outcome = "";
                try {
                    outcome = follow(app, game, name, spawns.get(name, ""), which, 60 * 30);
                } except Exception as error {
                    outcome = "error " + str(error);
                }
                expected = exit_map(destination);
                print("WALK", game, name, "->", destination, ":", outcome);
                if not outcome.endswith(" " + expected) and not outcome.endswith("the end") {
                    problems.append(game + " " + name + " -> " + destination + ": " + outcome);
                }
                if not only
                    and not expected.endswith(".pcx")
                    and expected not in visited
                    and expected not in queue
                {
                    queue.append(expected);
                    spawns[expected] = exit_spawn(destination);
                }
            }
        }
        print("WALK", game, "visited", len(visited), "maps:", " ".join(visited));
    }
    print("WALK PROBLEMS", len(problems));
    for problem in problems {
        print("WALK PROBLEM", problem);
    }
    renderer.close();
}
