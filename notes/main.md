# main

Native Quake I/II/III and generated Passion expeditions.

QP_GAME selects q1 (default), q2, q3 or passion. QP_PACK selects one of a
game's content packs instead (hipnotic, rogue, q1r, dopa, mg1, mg3, q1ctf,
xatrix, groundzero, q2ctf, teamarena; see engine/assets/content.jac) and
starts on its `start` map when it has one. QP_ASSETS overrides the game's
asset directory (the common parent for Passion). QP_MAP overrides the default
map basename (QP_MAP=mine2$mine1 begins at that spawn point); QP_SEED selects Passion's expedition seed.
QP_GRAYBOX=1 selects the development arena. QP_SMOKE=1 captures deterministic
views and exits. QP_CAPTURE=<frame>:<file.png> plays normally and saves one
full screenshot (HUD and weapon included) at that frame, then exits. All modes
require a graphical display. QP_CONFIG_DIR keeps the settings and bindings
somewhere other than HOME. QP_GENERATED=1 plays generated assets (textures,
sounds, models and music made by games/procgen) instead of the games' own;
QP_GENERATED_DIR keeps them somewhere other than ~/.quakepassion-generated.
QP_FRAME_LOG=<file.csv> records every frame's timings for scripts/frame_report.py,
and QP_FRAME_SECONDS=<n> exits after that long.
Arguments starting with "+" run as console commands
after the configuration (quake.rc's stuffcmds): `./qp +map e1m2 +god`.

## with entry

unrooted by design: worlds are rebuilt from data

every run; root is reserved for save games (phase 7)

The first level honours the saved skill before the app reads the rest
of its settings into the same shell.

QP_GENERATED=1 (or 0) plays the generated assets (or the games' own)
whatever the settings say.

A content pack is played by its game's rules.

A mistyped game is a usage error, reported before anything loads;
left to load_level it would end the run as an uncaught exception.

QP_MAP=mine2$mine1: begun at that spawn point, as a player coming
in by that way would be (Quake II's named starts).

The first level's generated assets, baked when missing or stale.

Q1 and Q2 play the fifth skill (Q3's Nightmare!) as Nightmare.

A Passion run begins: its first level made through the run,
which keeps it to begin again from and makes the next.

Entities saved from the studio that do not load must not take
the map with them: fall back to the map as shipped.

The editing studio (`edit`, F8); QP_EDIT=1 starts in it.

quake.rc's stuffcmds: `./qp +map e1m2 +god`.

QP_FAST=1: nothing drawn, no sound, a sixtieth of a second a frame as
fast as the machine goes (with QP_HEADLESS=1 and QP_AUTOPLAY=1, a check
of the level by the player bot).

QP_AUTOPLAY=1 hands the player's body to the player bot from the start.

Quake II's newgame is "map *ntro.cin+base1": the introduction first.

Quake III starts with the id logo (and its introduction the first time).
