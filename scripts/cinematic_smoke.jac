import os;
import time;
import zlib;

glob SMOKE_FILMS: list[str] = [
    "idlogo.RoQ",
    "intro.RoQ",
    "tier1.RoQ",
    "tier2.RoQ",
    "tier3.RoQ",
    "tier4.RoQ",
    "tier5.RoQ",
    "tier6.RoQ",
    "tier7.RoQ",
    "end.RoQ",
    "ntro.cin",
    "eou1_.cin",
    "end.cin",
];

def draw_picture(renderer: Renderer, player: CinematicPlayer, path: str);

with entry {
    os.makedirs(".jac/screenshots/films", exist_ok=True);
    wanted = [name for name in os.getenv("QP_FILMS", "").split(",") if name];
    shots = [int(text) for text in os.getenv("QP_FILM_SHOTS", "1,45,150,300").split(",") if text];
    renderer = Renderer();
    renderer.open_window();
    audio = Feedback();
    player = CinematicPlayer();
    for name in (wanted or SMOKE_FILMS) {
        game = "q3" if name.lower().endswith(".roq") else "q2";
        library = AssetLibrary(game=game);
        library.open(game_directory(game));
        if not library.exists("video/" + name) {
            print("FILM", name, "missing");
            library.close();
            continue;
        }
        data = library.read("video/" + name);
        library.close();
        started = time.perf_counter();
        player.play(name, data, audio);
        film = player.film;
        assert player.active and film is not None, name;
        step = 1.0 / float(film.frame_rate);
        pictures = 0;
        sum_all = 0;
        shown = -1;
        finished = False;
        while not finished {
            if player.frame != shown {
                shown = player.frame;
                pictures += 1;
                sum_all = zlib.crc32(player.pic, sum_all);
                if pictures in shots {
                    stem = name.lower().replace(".", "_");
                    draw_picture(
                        renderer,
                        player,
                        ".jac/screenshots/films/" + stem + "_" + str(pictures) + ".png",
                    );
                }
            }
            finished = player.advance(step * 0.999, False, audio) or player.idle;
        }
        seconds = time.perf_counter() - started;
        print(
            "FILM",
            name,
            str(player.width) + "x" + str(player.height),
            "rate",
            film.frame_rate,
            "pictures read",
            film.frame,
            "shown",
            pictures,
            "seconds",
            round(float(film.frame) / float(film.frame_rate), 2),
            "held" if player.idle else "ended",
            "crc",
            sum_all,
            "decode ms/picture",
            round(seconds * 1000.0 / float(max(1, film.frame)), 3),
        );
        player.stop(audio);
    }
    player.close(audio);
    if os.getenv("QP_FILM_FLOW", "") != "" {
        film_flow(renderer);
    }
    renderer.close();
    print("CINEMATIC SMOKE PASSED");
}

def run_frames(app: App, frames: int);
def press_key(app: App);

def film_flow(renderer: Renderer);
