# essence

Essences: the level graphs of the original levels a Passion level is made
from.

An essence is an original level's graph (`engine/level/`): where a body can
go, what bars the way and what opens it, what stands where, and how the
level is progressed through. It is read from the player's own game files the
first time it is wanted (the original loaded as the game loads it, its
monsters, items and triggers spawned so its openers can be found), proven,
and kept on disk with its verdict, so it is read once a machine. Only an
essence that proves clean (it finishes, nothing strands a player) is ever
made into a level; the others are kept with their verdict and passed over.

A run picks its essences by its seed, none twice in a run, leaning deeper
into the run toward the ones whose fights cost the most health.

## essence_folder

Where essences are kept: under QP_CONFIG_DIR (else the home folder),
never in the game's own folders.

## essence_path

The file an essence (`game:map`) is kept in.

## essence_clean

Whether a kept essence was proven clean (its notes carry the verdict).

## essence_lowest

A note of how hard an essence's fights are: the lowest health its
budgeted route fell to (kept in its notes).

## read_essence

Read an original (`game:map`) from the player's files: loaded at skill
1, its things spawned, its graph read and proven, and the verdict and
budget noted on it. Its own graph is torn down after.

## load_essence

An essence, from disk when it has been read before, else read now and
kept. None when the original is not among the player's files.

## save_essence

Keep an essence on disk: its graph, and beside it its notes alone (its
verdict, required tokens, budget), which picking from the pool reads
without reading the graph.

## kept_notes

What a kept essence's notes say (its verdict file; a graph kept without
one is read once and given one), or None when none is kept.

## notes_clean

Whether notes carry a clean verdict.

## essence_order

The essences a run may be made of, in the order its seed picks them:
every original, shuffled by the seed, those already known to have failed
their proof left out. Deeper levels lean toward hard ones by the order
`run_essences` gives.

## pick_essence

The essence of a run's level `depth`: the seed's order walked from the
level's place in it, the first that proves clean; deeper in the run (from
the third level), the hardest of the next three that do (the lowest health
their fights leave). None when none does.

## named_essence

The essence of an original named outright (`game:map`), clean or not:
for playing one on purpose.

## kept_donor

A clean essence already kept on disk, but for `besides` (`game:map`),
picked by the dice: what a splice may take a piece of without reading an
original. None when there is none.
