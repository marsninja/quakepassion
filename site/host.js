// The page's side of the game: fetch the game's files from the app, give the game the canvas
// as its window with those files as its own, and play it until it ends. The window, its
// graphics, its sound and what its user does are neojac's canvas host (`canvas_host`).
export async function run_game(canvas, play, bind, canvas_host, game_files, game_file, game) {
    const said = document.getElementById("said");
    const say = (words) => { if (said) said.textContent = words; };
    const files = new Map();
    try {
        const names = await game_files(game);
        for (const name of names) {
            say("Loading " + name);
            const kept = await game_file(name);
            files.set("home/quake-assets/" + name, new Uint8Array(await kept.read()));
        }
        if (names.length === 0) { say("The app has no files of " + game + " (QP_ASSETS, or ~/quake-assets)."); return; }
        const host = canvas_host(canvas, {
            files,
            env: { HOME: "/home", QP_GAME: game },
            titled: (title) => { if (title) document.title = title; },
        });
        bind(play, host);
        say("");
        await play();
        host.close();
        say("The game ended.");
    } catch (err) {
        say("The game stopped: " + (err && err.message ? err.message : err));
        console.error(err);
    }
}
