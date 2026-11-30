# QuakePassion

A heartfelt attempt to build a beautiful 3D engine in pure [Jac](https://github.com/jaseci-labs/jaseci) and raylib — one engine that loads the original assets of all three Quake games (Quake, Quake II, and Quake III Arena) and plays them.

## The Idea

QuakePassion is not a source port. It is a single, coherent engine with its own architecture and its own internal data model. Each game's assets load into one shared world graph, and each game's rules — movement, weapons, monsters, bots, triggers — are reproduced from the originals' behaviour, citing the original functions they follow (`PM_Friction`, `SV_Physics_Pusher`, `ai_run`, `BotAI`, ...), so each game plays like itself inside one engine.

Most importantly, this project is a showcase for Jac's **Object-Spatial Programming** paradigm. Everywhere it makes sense — the scene graph, entities, game logic, the structure of the engine itself — computation moves to data through walkers, nodes, and edges rather than the other way around.

## Why

Quake (and games in general) is the thing that got me into programming. This project celebrates that passion, and my admiration for the true GOAT, John Carmack, the man... the coder... the ninja who invented 3D games as we know it.

## What plays

- **Quake**: the full campaign, 32 maps (start, four episodes, end), with its monsters and bosses (Chthon, Shub-Niggurath), runes, secrets, intermissions and episode text.
- **Quake II**: the full campaign, 39 maps across its units, with hub returns, the help computer, cinematics, the monster roster and the final bosses.
- **Quake III Arena**: the single-player ladder from `arenas.txt`: free-for-all matches against botlib-driven bots (AAS routing, fuzzy item and weapon weights, chat), scoring, awards and the podium.
- **Passion**: a fourth mode of endless seeded runs: real three-dimensional levels built from all three games' assets and measured against the originals, each level's way out leading on to the next, made while the last is played. See [docs/passion.md](docs/passion.md).
- **Generated assets**: a setting (Settings, "Generated assets", or `QP_GENERATED=1`) under which every texture, sky, palette, font, HUD picture, sprite, model, monster, sound, voice, music track and film of all three games is made by code instead of read from their archives; only the levels' geometry and the games' scripts are kept. See [docs/generated-assets-status.md](docs/generated-assets-status.md).

Save/load, per-game key bindings, the console and settings work in all modes. An editing studio is being built into the engine ([docs/studio-status.md](docs/studio-status.md)). Network multiplayer and mods are out of scope. Known gaps are tracked per area in [docs/](docs/README.md).

## Setup

Assets are not included. Put your own archives here:

| Directory | Contents |
| --- | --- |
| `~/quake-assets/id1` | Quake `pak0.pak`, `pak1.pak` |
| `~/quake-assets/baseq2` | Quake II `pak*.pak` (plus loose `video/`, `music/` if you have them) |
| `~/quake-assets/baseq3` | Quake III `pak*.pk3` |

Mission packs and the 2021 Quake re-release's episodes go under the same
folder, in the folders their Steam installs use, and appear in the menu when
present ([docs/content-packs-status.md](docs/content-packs-status.md)):

| Directory | Contents |
| --- | --- |
| `~/quake-assets/quake/hipnotic`, `quake/rogue` | Scourge of Armagon, Dissolution of Eternity |
| `~/quake-assets/quake/rerelease/id1`, `dopa`, `mg1`, `mg3`, `ctf` | The re-release's Quake, its episodes and Threewave CTF |
| `~/quake-assets/quake2/xatrix`, `quake2/rogue`, `quake2/ctf` | The Reckoning, Ground Zero, Capture the Flag |
| `~/quake-assets/quake3/missionpack` | Team Arena |

Their maps load and can be walked; the monsters, weapons, items and map
mechanics they add are not implemented yet.

### Compiler

QuakePassion builds with [neojac](https://github.com/jaseci-labs/neojac), which
is one file and carries its own toolchain:

```bash
curl -fsSL https://github.com/jaseci-labs/neojac/releases/latest/download/install.sh | bash
neojac --version
```

The project is a neojac project: `jac.toml` holds its settings and
`archwire.jac` declares its apps and states which module imports what from
which, so no module writes an import of another. A module reads as its
declarations; its bodies are in `impl/<module>.impl.jac` beside it and what
its comments and docstrings said is in `notes/<module>.md`. `neojac check`
holds the whole project to that, and `neojac fmt --fix <files>` rewrites code
to it.

### raylib and the build

```bash
./scripts/stage_raylib.sh                      # builds raylib 6.0 for the engine into vendor/
neojac build qp -o qp                          # the game: qp/qp, with the raylib it loads beside it
./qp/qp
```

raylib's prebuilt libraries lack the JPG and TGA decoders the Q2/Q3 assets need,
and rlgl has no call for the depth comparison Quake III shader stages set nor
one to read the depth buffer its light flares are tested against, so the
script builds pinned sources with the decoders on and those two calls added
(`qpDepthFunc`, `qpReadDepth`); it needs a C compiler and `make` (Linux also needs the
X11/OpenGL development packages). Run it again after pulling a change to it:
a binary built against a newer script does not start with an older library.
Development and graphical validation happen on macOS; CI builds and tests on Linux.

### Windows

A Windows build is cross-compiled from Linux or macOS; the compiler writes the
executable itself, so there is no Windows toolchain to install.

```bash
./scripts/build_windows.sh                     # dist/windows: qp.exe, raylib.dll, z.dll
```

Copy `dist/windows` to the Windows machine and run `qp.exe` there. It looks for
the assets under `%USERPROFILE%\quake-assets`, laid out as above, and keeps its
settings and saves in `%USERPROFILE%`. The script needs
[zig](https://ziglang.org/download/) as its C cross-compiler for the two DLLs
(`scripts/stage_windows_libs.sh`): raylib as above, built without gamepad
support (see the script), and zlib, which other platforms link into the
executable.

Under WSL, build in Linux and run the Windows executable: a Linux `qp` shown
through WSLg cannot capture the mouse, and draws with a software renderer.

### In a browser

The app `web` is the same game as a WebAssembly module in a page: the engine
and raylib compiled for `wasm32-wasi`, drawn on a canvas through WebGL 2.

```bash
./scripts/stage_raylib_web.sh                  # builds raylib 6.0 for a page into vendor/libraylib.a
neojac dev web                                 # builds the app, serves it and prints its address
```

`neojac code` shows the same page in its App card (`Run web`). The app's server
reads the game's files from `~/quake-assets` (or `QP_ASSETS`) and the page
fetches them before the game starts. Click the canvas to capture the mouse and
to let the page sound: a browser allows neither before its user has touched
the page.

What is the page's is in three places: `web/raylib/` (raylib's platform and
audio device for a page that hosts it), `site/host.js` (the page's side of
them: WebGL 2 for OpenGL ES 3.0, input, the audio output, the files) and
`webmain.jac` (`boot` and `frame`, which the page calls: a page draws when a
frame returns to it, so the page runs the loop that `main.jac` runs on a
desktop).

The page plays Quake. Quake II and Quake III read compressed archives and need
zlib built for WebAssembly, which is not staged yet; light flares never show,
since WebGL gives no reading of the canvas's depth.

## Running

```bash
./qp/qp                             # Quake: e1m1
QP_GAME=q2 ./qp/qp                  # Quake II: the intro cinematic, then base1
QP_GAME=q3 QP_MAP=q3dm7 ./qp/qp     # a Quake III arena
QP_GAME=passion QP_SEED=42 ./qp/qp  # a Passion run from seed 42
./qp/qp +map e1m3 +god              # console commands after the configuration
```

| Variable | Effect |
| --- | --- |
| `QP_GAME` | `q1` (default), `q2`, `q3` or `passion` |
| `QP_PACK` | A content pack to play instead: a mission pack or re-release episode (`hipnotic`, `rogue`, `xatrix`, `teamarena`, ...; see [docs/content-packs-status.md](docs/content-packs-status.md)) |
| `QP_MAP` | Starting map basename (default `e1m1`, `base1`, `q3dm1`) |
| `QP_ASSETS` | Asset directory for the selected game (for Passion, the parent of all three) |
| `QP_SEED` | The seed of a Passion run |
| `QP_WALK=0` | Start in free flight instead of walking |
| `QP_CONFIG_DIR` | Where settings and bindings live (default `$HOME`) |
| `QP_CAPTURE=<frame>:<file.png>` | Play normally, save one full screenshot at that frame, exit |
| `QP_SMOKE=1` | Capture a fixed set of views and exit (validation) |
| `QP_GRAYBOX=1` | The two-room development arena instead of a level |
| `QP_EDIT=1` | Start in the studio (the `edit` command, F8) |
| `QP_OVERRIDES` | Where the studio saves a map's edited entities (default `.quakepassion-overrides` beside the settings) |
| `QP_RENDER_LEGACY=1` | Draw models and effect cubes through the old CPU/immediate-mode path, for comparison |

The tools and the acceptance runs read further `QP_*` variables of their own;
each documents them in its notes (`tools/notes/`, `tests/acceptance/notes/`).

## Controls, console and settings

Each game binds keys from its own `default.cfg`. QuakePassion adds a layer on
top (`games/controls.jac`): **WASD** and the mouse wheel for weapons in Q1/Q2,
**F3** for the diagnostic overlay (`qp_overlay`), **F4** for free flight
(`noclip`), and quick save/load on **F6**/**F9** in Q3 (Q1 and Q2 bind their own).
A click captures the mouse.

- **Console**: **`** (or **Shift+Escape**). It is the originals' command
  shell (`engine/console/`): cvars, commands and aliases are nodes in a graph
  the shell searches. `bind`, `unbind`, `bindlist`, `set`, `seta`, `toggle`,
  `reset`, `cvarlist`, `cmdlist`, `alias`, `exec`, `vstr`, `map`, `god`,
  `noclip`, `give`, `impulse`, `save`, `load`, `screenshot`, `vid_restart` and
  `quit` work as in the originals; **Tab** completes names.
- **Menu**: **Escape** opens the level menu: pick a game tab, one of its
  content packs (**Left**/**Right**) and a map, or open
  **Settings** (field of view, sensitivity, volume, skill, God mode and more,
  each a cvar) or **Controls** (the game's Customize Controls: Enter then a key
  binds, Backspace clears).
- **Window**: **Alt+Enter** toggles fullscreen; the window can be resized.
- **Files**: settings (archived cvars) are written as a console script to
  `~/.quakepassion-settings.txt`, and each game's bindings to
  `~/.quakepassion-<game>-bindings.cfg`; `QP_CONFIG_DIR` moves both. Saves
  (`~/.quakepassion-save*.txt`) and Q3 ladder progress and awards stay in `$HOME`.

More detail: [menu, console and bindings](docs/menu-console-status.md).

## Architecture

```
archwire.jac    the project's layers, its apps, and every import between its modules as a wire
main.jac        the desktop entry; webmain.jac the page's; both start what launch.jac makes
engine/         the game-agnostic engine
  math/         vectors, boxes, orientation, interpolation
  physics/      hull and patch collision
  formats/      BSP29/38/46, MDL/MD2/MD3, sprites, WAL/WAD, CIN, WAV, AAS and bot files
  assets/       PAK/PK3 archives, asset catalog, materials
  console/      cvars and the command shell
  world/        the world graph: areas, entities, movers, triggers, combat, monsters, bots,
                and per-game movement (pmove)
  nav/          a level's areas compiled for routing
  input/        keys, bindings, move commands
  level/        what a level is as a whole: its graph, routes, a solved plan and the player that follows it
  render/       GPU world meshes, models, particles, HUDs, view weapons, effects
  audio/        positional sounds and music streams
  core/         the application: App loop, fixed-step clocks, menu, console, campaign state,
                saves, preferences, cinematics
editor/         the studio (camera, project, studio) and the workshop it is built from:
                geometry, models, map files, compilers, the document, the asset explorer,
                its interface toolkit and its tools
games/          per-game data and rules: weapons, items, enemies, arenas, bot files, controls
  passion/      the Passion generator
  procgen/      generated art, sound and music
site/, web/     the page that hosts the game in a browser, and raylib's platform for it
tools/          one program of tools, a command each: bake, forge, proofs, audits, benchmarks, profilers
tests/          test suites (one file per area)
  acceptance/   runs over the installed games: map sweep, walkthroughs, map views, studio sessions
scripts/        shell scripts that stage raylib and the Windows build
```

### Layers

`archwire.jac` groups the modules into layers, and the compiler holds the
project to them: a layer takes only from the layers before it, and every flow
between two layers is a rule the archwire states. `neojac arch` draws them, and
`neojac code` shows the same picture to click through.

| Layer | Holds | Takes from |
| --- | --- | --- |
| `engine` | `engine/` but `core/`: `math`, `physics`, `formats`, `assets`, `console`, `world`, `nav`, `input`, `level`, `render`, `audio`, each a layer inside it | nothing of the project |
| `workshop` | the studio's parts, `editor/*/`: `geometry`, `model`, `mapfiles`, `compile`, `classes`, `document`, `explorer`, `ui`, `tools` | `engine` |
| `games` | `rosters` (each game's weapons, items, enemies, arenas), `passion`, `procgen`, `levels` | `engine`, `workshop` (Passion builds its levels with the studio's parts) |
| `application` | `engine/core/`: the running game | `engine`, `games` |
| `studio` | the editor itself | all of the above |
| `programs` | `launch`, `main`, `webmain`, `site/`, `tools/` | all of the above |
| `checks` | `tests/` | all of the above |

A module that needs something from a later layer is in the wrong place, or the
thing it needs is.

The world is a Jac graph (`engine/world/world.jac`). A level's BSP tree becomes
`Split` and `BspArea` (leaf) nodes joined by `Front`/`Back` edges, and walkers
query it: `Locate` finds the camera's leaf, `CollectFaces` gathers the faces of
the visible leaves, `TraceLightPoint` samples the lightmap under a model
(`engine/world/level.jac`). Entities, movers, triggers, monsters, items and
lights are nodes linked into the world, and their relationships are typed
edges: a signal's `Targets` and `Kills`, a monster's `Patrols` to its path
corners, a train's `TrackNext` route, the bots' AAS areas joined through
`Exits`/`Enters` passages, the console's `Declares` to its names. Engine systems are walkers: each 120 Hz physics tick spawns
passes such as `SignalTick`, `TrainTick` and `CombatTick` over the graph, and
frames draw bodies interpolated between their last two ticks. `engine/` holds mechanisms
shared by all three games; where the games differ, a per-game profile or table
(`MovementProfile`, `games/weapons.jac`, `games/enemies.jac`) selects the
original rule.

## Testing and validation

```bash
neojac check                                    # every program of the project, and its rules
neojac test                                     # the unit suites, each test a run of its own
neojac test tests/door_tests.jac -k "reverses"  # one suite, the tests whose names say "reverses"
neojac run tools -- help                        # the tools, a command each (bake, forge, proof, bench, ...)
QP_ACCEPTANCE=1 neojac test tests/acceptance    # the runs over the installed games (a desktop, assets, hours)
QP_ACCEPTANCE=1 neojac test tests/acceptance/campaign_walkthrough_tests.jac   # one of them
```

The project is three programs (`archwire.jac`'s apps): `qp`, the game; `web`,
the game in a page; and `tools`. What checks the game is a test: the unit
suites need no game files, and the acceptance runs under `tests/acceptance/`
pass at once unless `QP_ACCEPTANCE=1` asks for them. See
[validation tooling](docs/validation-tooling-status.md) for the full set.

## Documentation

[docs/README.md](docs/README.md) indexes the status docs: what each area does,
how it is validated, and what remains.
