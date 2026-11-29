# launch

What the game is started as: the level and the app the environment and the command line ask for,
for whatever runs its frames (main's loop, or a page).

## launch_app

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
