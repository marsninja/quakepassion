# minefact

Shapes and set-pieces Quake II's mines and factory share in their
prefabs (mintro, mine1 to mine4, fact1 to fact3), drawn in a prefab's own
cells through its `Raising`: floor slabs over open floor, hurting volumes,
timed sparks, stashes behind panels that break, presses and carts.

Each wiring goes through the prefab's `Cue` / `Fires` graph.

## slab

A floor slab `thick` lifts thick, its top at lift `z` over the cells
x0..x1, y0..y1: a gallery, a catwalk, a bridge over open floor.

## hurt

Quake II's hurting volume over a box of the prefab's cells (z in lifts):
`damage` a tick to whatever stands in it (lava's heat, a crusher's foot,
a live cable). Answers its cue (firing it turns a toggled hurt on or off).

## burning

A pool of lava or slime (`code` 4 or 3) in the cells x0..x1, y0..y1,
from lift z0 to z1, with a hurting volume over its liquid as Quake II's
pits have. Answers the pool's space.

## sparking

A broken pipe or panel at (x, y), `z` lifts up, that sparks the way
`direction` goes (0 +x ... 3 -y) every `seconds` or so: Quake II's
func_timer firing a target_splash. Answers the timer's cue.

## stash

A stash: a closet of the prefab's cells x..x+2, y..y+2 from lift `z`
(cut into solid the caller drew), behind a panel a cell thick on its face
`face` (0 +x ... 3 -y) that breaks when shot; inside, the secret's touch
(when `hidden`) and `item`. The panel's cell is carved too, so it breaks
open on air. Answers the panel's cue (what its breaking fires).

## charges

Charges that go off one after another when `cue` fires: an explosion at
each of `points` ([x, y, z] in the prefab's cells, z in lifts), `step`
seconds apart, each through a relay of its own.

## press

A press: a block of the prefab's cells `size` [x, y, lifts] that rides
up and down between lift `low` and lift `high` at (x, y), pausing at each
(Quake II's stamping and drilling machines, a func_train between two
stops). Answers its train's cue.

## cart

A cart: a platform three cells square riding back and forth between
`stops` ([x, y, z] each, the low corner, z in lifts) along rails (a mine's
ore cart, a factory's carrier), waiting `pause` seconds at each. Answers
its train's cue.

## timer_off

Quake II's timer that waits to be fired: firing it starts it, firing it
again stops it (a run of charges set off and later stopped). It fires
what it is wired to every `seconds` or so while it runs.

## port_door

A door across the opening of a way (`port`) of a prefab `long` by
`wide` cells, that rises when `cue` fires and stays open (a way on
opened by a counter, a switch, a valve).

## sealed

A door drawn shut across a doorway's niche (a way that goes nowhere: a
start's way in, a sealed exit), as a wall the door's material shows on,
in a port's opening of a prefab `long` by `wide` cells.

## crusher

A crusher: a block of the prefab's cells `size` [x, y, lifts] slamming
down from lift `high` to lift `low` at (x, y) and up again, pausing at
each, hurting `damage` whatever it is stopped by (Quake II's stamping
presses, func_train with dmg). Answers its train's cue.

## quake

Quake II's earthquake: when its cue fires, the ground shakes for
`seconds` (a cave-in, a blast deep in the rock).
