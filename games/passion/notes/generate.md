# generate

Generate a Passion level: an essence picked, and a level made for it.

A run is a seed. Each of its levels takes an essence, the level graph of
one of the original levels of the three games (`essence.jac`), picked by
the seed and the level's depth, and makes a new level of brushes for it:

1. the essence is transformed (mirrored and turned, its keys and switches
   moved to other places still reached before what they open);
2. a level is sculpted round its places (`sculpt.jac`) and cast from its
   graph (`cast.jac`): its gates, openers, teleporters and way out, and a
   population cast afresh to its budget;
3. the level is compiled, then its own level graph is read off it and
   proven: a level whose graph does not prove clean is never played. Up to
   four candidates are made (laid out anew, re-embedded or with a piece of
   another essence spliced in; transformed fully; turned only; as the
   essence lies); the first that proves is lit and played.

Names: `v4-<seed>` is a run's first level and `v4-<seed>-<n>` its level n;
`trace-<map>` makes a level from one original's essence named outright
(`trace-e1m1`, `trace-base1`, `trace-q3dm6`), and leads on into a run of
its own seed. Nothing but the essences is kept on disk.

A run named `pf-<seed>` is made by the other engine: each level assembled
from prefabs drawn from the original levels (`assemble.jac`), then
compiled, proven and lit the same way.

## VERSION

Faces lit between a bake's pauses.

## Survey

How a level was made: its run and depth, the essence it was made for,
the candidates tried and why any were turned down, what was cast, its map
items, and its proof.

## Survey.atlas

The level's own graph as read off it, and its proof's verdict.

## traced_essence

The original (`game:map`) a `trace-<map>` name makes a level of, or ""
for another name.

## run_of

The run and depth a level's name stands for: `v4-<run>` is the first
level of the run seeded `run` (1 to 2147483646, without leading zeros),
`v4-<run>-<depth>` its level `depth` (2 to 9999); a traced level is the
first of a run of its own.

## level_engine

The engine a level's name is made by: `pf` (the originals' own
stretches) for a `pf-` name, `pfh` (the hand-made prefabs, after every original) for a
`pfh-` one, else the essences' (`v4`).

## level_name

The name of a run's level, made by `engine`.

## next_level

The level after one in its run, made by the same engine.

## level_seed

The seed a run's level is made from: the run's own for its first, and
for each after it a seed of its own drawn from the two.

## seed_from

The seed a level's name stands for.

## Forge

A level being made a step at a time, so that one can be made while
another waits on it or the studio watches: what it has made so far (the
survey, the scene, its compile and its light), and how far it has got.

## Forge.materials

The materials to build with: one set kept through a run reads the
games' archives once and each texture once.

## Forge.stage

The stage it is at (essence, sculpt, compile, prove, bake, ready)
and the step it last took within it.

## Forge.advance

Go on for up to `budget` seconds (a step at least). True once the
level is made, or could not be (`failure` says why).

## Forge.complete

Make the rest at once.

## Forge.share

How far it has got, from 0 to 1.

## forge_note

A line on how a level is being made, appended to the file QP_FORGE_LOG
names (when it names one) and closed at once.

## forge_steps

The steps of a forge: the essence, then candidates (sculpted, cast,
compiled, proven) until one proves clean, then its light.

A run's level that no candidate of its essence proves for goes on to
the next essence in its seed's order (a named one has only itself).

QP_FORGE_NOBAKE=1 leaves the light out (the games' files still read,
for tools that prove levels with their pickups).

## essence_steps

The candidates for one essence, into the forge's survey: transformed,
sculpted, cast, compiled and proven, the first that proves kept.

The first candidate is laid out anew (re-embedded, or with a piece
of another essence spliced in); then the essence transformed in
full, turned only, and as it lies.

QP_PASSION_UNPROVEN=1 plays the last candidate when none proves
(to look at what the proof found).

## prefab_steps

The candidates of a level assembled from prefabs, into the forge's
survey: each assembled from a seed of its own, compiled and proven, the
first that proves kept (the last when none does, so the pilot can be
played and looked at; `forge_steps` notes it).

When none proves clean, the first that can at least be finished is
played (else the last made), so the pilot can be looked at.

QP_PREFAB_CANDIDATE=n makes that candidate alone (to look at it).

A candidate woven (ways back, hatches...) that does not prove is
tried again as laid, without its hatches and then unwoven, before the
next is laid.

Woven and failing: the same again with less of its weaving, when
it cut something that less weaving leaves out.

## prove_made

Prove a level as made: opened in a world of its own as the game opens
it, its things spawned, its own graph read off it and proven, its budget
walked. Answers whether it proves clean, and a line on how it went.

The originals' own stretches keep the originals' dead ends (a pit
nothing climbs out of): pruned and proven again, as an essence is.

The weapons where the player starts are held from the first step.

QP_FORGE_BUDGET=1: the ledger walked along the route, a line a fight
or a supply taken.

A made level always has a way out: a graph with no place at it (read
as an arena) has it where no body comes, and does not prove.

## outside_places

Places of a made level where the sculpture has no air (a body got
outside the walls): how many, and a few of the moves that lead there from
inside.

## open_made

A made level opened as a level of `world`: its compiled BSP, and the way
out as a contact exit over the gate cast for it.

## generate

Generate the level a name stands for, as a level of `world`: from
`forged` when that forge has made this level, else made now, its materials
read from the games under `directory`.

## open_forged

Open what a forge made as a level of `world`: its compiled level, the
survey kept beside it, and the way out.

A level begun again after a death reopens its forge: its survey leaves
the world it was in (torn down when the new one opens) first.

## survey_of

The survey a world's level was made from.
