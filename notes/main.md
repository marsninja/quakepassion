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
