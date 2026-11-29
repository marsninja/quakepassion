# run

A Passion run: one seed, its levels played one after another.

The run's first level is `v4-<seed>`; reaching a level's way out goes on to
the next (`v4-<seed>-2`, `-3`, ...), each made from the run's seed and its
depth, so a seed always plays the same run. The next level is made when
the way out is reached (`Forge`), its progress on the tally. Only the
essences are kept on disk: the level being played is kept in memory to
begin again from after a death.

The run is a node, and each level cleared hangs off it in order: what the
end of a level tallies is read off those.

## PLAY_BUDGET

Seconds a frame given to making the next level while one is played, and
while its way out waits on it.

## Run

A run: its seed, how deep it has gone, the forge of the level being
played and of the next, the materials both are built with, and the player
as they came into the level being played (a death begins it again so).

## Run.engine

The engine its levels are made by (`v4` essences, `pf` prefabs).

## Run.opening

The level being opened, until it has opened.

## Run.leaving

The level's way out has been reached and the next is wanted.

## Run.began

When the level being played began, by the app's clock.

## Run.shared_materials

The materials the run builds with, made once.

Every game's archives opened while the first level is made, not
in the middle of a level being played.

## Run.forge_for

A forge for one of the run's levels: the one made ahead, or the
level being played (to begin again), when they are that level; else a
new one.

## Run.entered

A level of the run has opened: it is the one played now, and the
next is begun.

## Run.plays

Whether the level named is the one the run is playing (a scene the
studio plays is not).

## Run.opened

The level being opened has opened.

## Run.forge_ahead

Make more of the next level, for up to `budget` seconds. True once
it is made (or could not be).

Nothing while a level is played: a level is made in a few long
steps (reading an essence, proving a level), made when its way out
is reached.

## Run.ahead_share

How far the next level has got, from 0 to 1.

## Run.cleared

The level being played has been cleared: note it.

## Run.cleared_levels

The levels cleared so far, in order.

## Run.tally

The end of a level, in a line: the run, the level, its kills and
time, and the next level's state.

## Cleared

A level of a run, cleared: which, how deep, its kills and how long it
took.

## clock_text

Minutes and seconds.

## run_of_level

The run a level's name belongs to: `run` when it is that run, else a
new run of the name's seed.

A run's first level asked for again starts the run afresh, unless
it is the level being played (begun again after a death).

## run_title

How a level's name reads on the HUD: the run and the level.
