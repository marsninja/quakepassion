impl Game -> JsxElement {
    return <main><canvas id="game" tabindex="0"></canvas><p id="said"></p></main>;
}

impl say(words: str) {
    document.getElementById("said").textContent = words;
}

impl titled(title: str) {
    if title != "" {
        document.title = title;
    }
}

impl play(game: str) {
    names = await game_files(game);
    if len(names) == 0 {
        say(f"The app has no files of {game} (QP_ASSETS, or ~/quake-assets).");
        return;
    }
    files: dict[str, bytes] = {};
    for name in names {
        say(f"Loading {name}");
        kept = await game_file(name);
        files[f"home/quake-assets/{name}"] = await kept.read();
    }
    host = canvas_host(
        document.getElementById("game"),
        {"files": files, "env": {"HOME": "/home", "QP_GAME": game}, "titled": titled},
    );
    say("");
    try {
        await run_program("qpweb", host);
        say("The game ended.");
    } except Exception as e {
        say(f"The game stopped: {e}");
    }
    host.close();
}
