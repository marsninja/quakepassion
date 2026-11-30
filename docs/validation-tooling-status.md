# Validation tooling

How QuakePassion is checked. Everything that checks the game is a test, run
by `neojac test`: unit suites that need no game files, and acceptance runs
that load the original maps, drive the real game loop and check screenshots.
What makes or measures something is a command of one program, `tools`. The
original game files are never in the repository; what reads them takes them
from `~/quake-assets/{id1,baseq2,baseq3}` (`QP_ASSETS` names another place).

Setup (raylib with JPG/TGA, `scripts/stage_raylib.sh`) is in the
[README](../README.md).

## Unit tests

`tests/*_tests.jac`, one file per area. They need no game assets or window
(the checks that read original Q2 and Q3 films, in `cinematic_tests`, return
early without them).

```sh
neojac test                                             # all of them
neojac test tests/console_shell_tests.jac               # one file
neojac test tests/door_tests.jac -k "reverses"          # the tests whose names say so
```

Each module with tests builds into a runner of its own and each test is a run
of that runner by itself. CI (`.github/workflows/jac-test.yml`) installs
neojac, stages raylib, checks the project, builds `qp` and runs the tests.

`tests/compiler_regressions_tests.jac` holds the compiler defects this project
met, a test each ([jac native fixes](jac-native-fixes.md)).

## Acceptance runs

`tests/acceptance/*_tests.jac` run over the installed games. They need the
games' files, most a desktop and some an hour, so each test passes at once
unless `QP_ACCEPTANCE=1` asks for it:

```sh
neojac build qp -o qp                                                        # the views and the studio sessions drive the built game
QP_ACCEPTANCE=1 neojac test tests/acceptance                                 # all of them
QP_ACCEPTANCE=1 neojac test tests/acceptance/quake_views_tests.jac -k q1     # one game's views
QP_ACCEPTANCE=1 neojac test tests/acceptance/studio_sessions_tests.jac -k "studio bake "
```

A run that passes prints nothing, as any test; a run that fails prints what
it found. To read a run's lines as it goes, build its runner and run that:
`neojac test tests/acceptance/map_sweep_tests.jac -o /tmp/sweep`, then
`QP_ACCEPTANCE=1 DYLD_LIBRARY_PATH=vendor /tmp/sweep` (`LD_LIBRARY_PATH` on
Linux).

| Suite | Checks | Output |
|---|---|---|
| `quake_views_tests.jac` (a test a game; `QP_VIEW_MAPS`, `QP_BINARY`) | `qp` with `QP_SMOKE=1` per map: five captures (PVS on/off at spawn, a turn, PVS on/off after moving); PVS pairs differ by at most 16 pixels of the 1280×720 window (captures are the framebuffer, so on a HiDPI display they are 2560×1440 and the allowance scales with them); the turn and move change the view | `.jac/screenshots/<game>/<map>/` |
| `studio_sessions_tests.jac` (a test a session; `QP_BINARY`, `QP_HEADLESS=1` for no window) | The studio driven by scripted input in the real game, each session by its `tests/acceptance/studio/<name>_session.cfg` (see [studio](studio-status.md)) | `.jac/screenshots/studio/` |
| `map_sweep_tests.jac`, `campaign_walkthrough_tests.jac`, `arena_ladder_walkthrough_tests.jac` | Whole-game sweeps and walkthroughs, below | |

`tests/png_checks.jac` decodes the captures (all five PNG filters, RGB and
RGBA), rejects blank images and counts differing pixels
(`tests/validation_images_tests.jac`).

A `QP_SMOKE` run reads no saved settings, opens the 1280×720 window whatever
the game's `default.cfg` asks for (Quake II's sets `vid_fullscreen 1`), and
holds the clock from three frames before each PVS-on capture to its PVS-off
partner (a capture reads the framebuffer after the swap, which may hold an
earlier frame), so the pair shows one moment of every animated surface, model
and sky.

### Whole-game sweeps and walkthroughs

- **`map_sweep_tests.jac`** (`QP_SWEEP_GAMES=q3` limits it): every original
  Q1, Q2 and Q3 map loads through the `App` as the menu loads it, simulates two
  seconds with its monsters, bots, movers and effects, and renders a frame to
  `.jac/screenshots/sweep/<game>_<map>.png`. Failures are reported per map;
  the sweep never stops at the first. On 2026-09-23 all 121 maps passed
  (every Q1 and Q2 map, and all 36 Q3 maps including CTF and test maps). The
  sweep found and led to fixes for q3tourney6's fog indices past its fog list
  and q3dm19's AAS version 4 bot file.
- **`campaign_walkthrough_tests.jac`** (`QP_WALK_GAMES`, `QP_WALK_ONLY`):
  follows every Q1 and Q2 level exit through the real game loop, placing the
  player in the exit or a trigger chain that reaches it and passing stats
  screens; exits no touch trigger reaches are fired directly and reported.
  Every map is also played for a few seconds in god mode. Each frame is a
  sixtieth of a second of game time (`QP_WALK_DT`; 0 for the renderer's own
  frame time), so the run does not depend on the display pacing its frames.
- **`arena_ladder_walkthrough_tests.jac`** (`QP_LADDER_ONLY`,
  `QP_SECONDS`): plays each Q3 ladder arena with the bots fighting, then gives
  the player the frag limit and checks the podium, postgame and the next
  arena. Each frame is a sixtieth of a second of game time (`QP_WALK_DT`), as
  in the campaign walkthrough. Each arena's line counts the bots, the bots'
  frags, the bots that moved less than 64 units and the pickups the bots
  know as level items. A bot's death gets a line of its own: the means and
  the killer, where it last stood and on which travel type, the velocity it
  left the ground with (270 up is a jump, a few units down a step off an
  edge), its steering and its travel's move there, and for a leg on a mover
  where the mover was. A bot that hardly moved gets one too: its AI nodes
  by frame, its area and the ways out of it, and how many level items it
  wants and can reach.

The walkthroughs fail with the problems they found; before November 2026
they were programs that printed them and ended.

## Tools

`tools/` is one program, a command for each tool:

```sh
neojac run tools -- help                       # the commands, a line each
neojac run tools -- bake q3 /tmp/gen           # one of them
QP_MAPS="q1:e1m1" neojac run tools -- proof    # their QP_* variables go in front
```

| Command | Module | Does |
|---|---|---|
| `proof` (`QP_MAPS`, `QP_PROOF_GAMES`, `QP_PROOF_CORPUS`) | `level_proof` | The level graph of original levels read and proven (finishes, softlocks, required tokens, budget) and why one does not prove; with `QP_PROOF_CORPUS=1` kept as Passion's essences |
| `forge` (`QP_LEVELS`, `QP_FORGE_AT`) | `passion_forge` | Passion levels made as the game makes them: the essence, each candidate's proof and why one was passed over |
| `blueprint`, `look`, `kits` | `passion_blueprint`, `passion_look`, `passion_kits` | Originals read as blueprints; views of a level saved from given places; `games/passion/level_kits.jac` written from the originals' palettes |
| `entities`, `chains` (Q1/Q2; `QP_AUDIT_GAMES`, `QP_AUDIT_MAPS`) | `audit_campaigns`, `chain_audit` | Entity inventory of the installed maps; per-map exits, disabled movers and triggers, unactivated targets |
| `bake`, `coverage` | `generated_bake`, `generated_coverage` | A game's generated assets baked into an archive; what the generator covers of a game and what it leaves ([generated assets](generated-assets-status.md)) |
| `scriptlib` | `embed_script_library` | `editor/document/scriptlib.jac` written from `editor/userland/qp.jac`; `tests/studio_scripting_tests.jac` fails when the two differ |
| `effects` | `effects_gallery` | One still frame per game with every effect kind posed at fixed ages (`effects_<game>.png`), for comparing effect renderers by eye |
| `ui` | `ui_gallery` | The studio's interface toolkit on its own, every widget in one window |
| `bench` (`QP_BENCH_MAPS`; `QP_BENCH_SHOTS=1` and `QP_BENCH_DT` for four views per map at the same animation moment) | `render_benchmark` | Frame time and per-stage render cost on original maps |
| `frags` | `bot_frag_run` | A long headless arena match that says how hard the bots fight |
| `profile-maps`, `profile-gameplay`, `profile-lighting`, `profile-nav`, `profile-bot-render`, `profile-bot-think` | the profilers | Listed in [performance](performance-status.md) |

Each tool's notes (`tools/notes/<module>.md`) say what it reads and prints.

The per-area smokes, their `validate_*` drivers and the one-off probes were
removed in November 2026; an area is checked by its unit suite and by playing
it. They remain in the repository's history.

## Looking at levels

Passion levels are looked at in the game itself: `QP_CAPTURE=<frame>:<file>` takes one screenshot, and the console's `setviewpos x y z [yaw] [pitch]` (in one `+` argument, `wait` between commands) stands the camera where it is wanted. `QP_PASSION_UNPROVEN=1` plays a level whose candidates all failed their proof, to look at what the proof found.

## Capture modes of `qp`

- `QP_SMOKE=1`: a deterministic capture sequence (`qp_quake_pvs.png`,
  `_all`, `_turn`, `_moved_pvs`, `_moved_all` in the working directory) that
  prints face counts and exits; the user's bindings are not loaded.
- `QP_CAPTURE=<frame>:<file.png>`: play normally and save one full screenshot
  (HUD and view weapon included) at that frame, then exit.
- Both need a graphical display; so do the acceptance runs.

## Limitations

- Screenshot checks establish that views render, change and cull
  consistently; they do not compare against the original games' renderers.
- Graphical checks are run by hand on a desktop; CI runs only the unit tests
  and native builds.
