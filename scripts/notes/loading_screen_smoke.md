# loading_screen_smoke

Each game's loading screen as a level load shows it, saved to
.jac/screenshots/loading/: Quake's gfx/loading.lmp over the view and status
bar, Quake II's pics/loading.pcx over the last frame and over black after a
film, and Quake III's information screen with the next arena's levelshot.

    jac build scripts/loading_screen_smoke.jac --native -o .jac/loading-screen-smoke
    DYLD_LIBRARY_PATH=vendor .jac/loading-screen-smoke

## shoot

Draw the loading screen for `following` and save it. It is drawn twice,
so the capture reads a frame that was presented.

## with entry

An arena without a levelshot takes menu/art/unknownmap.
