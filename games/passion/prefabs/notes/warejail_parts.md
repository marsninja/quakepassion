# warejail_parts

Set-pieces the Quake II warehouse and prison stretches share (ware1,
ware2, jail1..jail5, security), drawn in a prefab's own cells through its
`Raising` and wired through the `Cue` / `Fires` graph: a shutter across a
way out opened from elsewhere, the key as a cue, crates riding a belt, a
panel sparking on a timer, guards brought in by a cue, a stash behind a
panel that breaks.

## shutter

A pair of shutters across the doorway `port` makes in the prefab's wall
(the wall's own cell, the port's width and height, split at its middle),
shut until their cue fires: Quake II's "This door is opened elsewhere".

## inside_port

The cells just inside the doorway `port` makes, as a box of the
prefab's cells [x0, y0, x1, y1] (two cells deep).

## outside_port

The cells just outside the doorway `port` makes, in the passage beyond
the prefab's face, as a box [x0, y0, x1, y1] (two cells deep).

## auto_shutters

Shutters across the ways out `ports` that open as a body comes up to
them from either side (a touch just inside each and one just outside,
Quake II's doors fired by a trigger_multiple), each pair now and then
(`chance`).

And one just outside, in the passage, so a body coming back the
other way is not shut out.

## key_cue

The key (`key_silver`, `key_gold`) lying on a floor as a cue: taking it
fires what it is wired to (Quake II's power cube, its pass).

## belt_crates

Crates riding a conveyor belt: `count` crates two cells square and
`high` lifts tall riding to and fro along the belt's top on lift `z`,
each over its own length of it, from (x0, y) to (x1, y) when `along_x`,
else from (y, x0) to (y, x1) (the belt two cells wide from `y`). Answers
the trains' cues (they run from the start).

## sparking

A broken panel at (x, y), `z` lifts up, sparking out the way
`direction` goes (0 +x ... 3 -y) every `every` seconds or so.

## guards

Guards brought in when `cue` fires (Quake II's TRIGGER_SPAWN, Quake's
waking): one of `kinds` (in turn) at each spot [x, y] on lift `z`, facing
`angle`. Answers the cue they wait on.

## charges

Charges going off one after another when `cue` fires: an explosion at
each of `spots` [x, y, z] (z in lifts), `gap` seconds apart.

## stash

A stash: a closet of the prefab's cells x0..x1, y0..y1 on lift `z`
(carved out of what is solid there), behind a panel in its face toward
the room (the cell line beyond the closet the way `face` goes, 0 +x ...
3 -y) that breaks when shot; inside, a secret and `item` of `game`'s.

## keep_row

A flight of stairs as cells kept clear of railings at its top: the
cells (x, y) .. along the way `direction` goes from (x, y), `width`
across, on lift `z` (the floor the flight lands on).

## port_near

Whether a way out of `ports` stands at `face` on lift `floor`, near
`along` (within `reach` cells).

## called_lift

A lift called down: a plat over the cells x0..x1, y0..y1 drawn at lift
`top`, where it waits (Quake's func_plat with a targetname) until its cue
fires; then it comes down to `bottom` and rides as any plat.

## closets

Closets along a wall that open when `cue` fires: each three cells wide
at `xs` (x0 each), carved from the cell line y = `line` the way `out`
goes (+1 or -1) three cells deep on lift `z`, its door in the wall's
cell, a foe of `kinds` (in turn) inside facing the room (`angle`).

## gate_pair

An end's way in for Quake II: a hall from the near wall to the cell
line `wall`, its way in cut, and a pair of doors through `wall` into the
room beyond (from `wall` to the far wall, lifts `low` to `tall`), the
door `panels` panels two cells wide each (a loading bay's big door when
four), all wanting `key` when one is given (a gate). Answers the room
beyond.

The panels side by side, touching, so they open as one (a key
taken once).

## post_button

A button on a post: a pillar a cell square at (x, y) from lift `z`
three lifts high, the button on its face toward `direction` (0 +x ... 3
-y), pushed (or shot) as a cue.

## crane

A crane's crate riding to and fro high over a floor: a train two cells
square and two lifts high from (x, a) to (x, b) on lift `z` (from (a, x)
to (b, x) when `along_x`), out of a body's reach.

## laser

Quake II's laser: a beam from (x, y), `z` lifts up, out the way
`direction` goes (0 +x ... 3 -y) to the first wall, hurting whoever
crosses it; on from the start when `on`, and toggled each time its cue
fires (a security grid a button shuts off).

A name of its own, so each cue firing it reaches it alone.

## laser_grid

A grid of lasers across a hall: beams from the wall at the cell line
y = `y` (pointing +y, or -y when `back`) at each x of `xs`, at each
height of `heights` (lifts over lift `z`). Answers their cues.

## bars

Quake II's bars: a wall of the prefab's cells (a cell's bars, a
grate) there from the start and gone, or back, each time its cue fires
(func_wall TOGGLE and START_ON).

## drip

A leaking pipe at (x, y), `z` lifts up, dripping water every `every`
seconds or so (a timer and Quake II's splash, falling).

## hurt

A hurting box of the prefab's cells (a live wire's current in water,
scalding steam): Quake II's trigger_hurt, `damage` a second; on from the
start when `on`, toggled each time its cue fires.

## merlons

Merlons along the outer edge of a wall's top: a block a cell square and
two lifts high on lift `z` every other cell from x `start` to `finish` on
the cell line y = `line`.

## sweeper

A sweeping laser: a small block riding to and fro between (x0, y0) and
(x1, y1) on lift `z` (a train, fast, running from the start), and a laser
from (lx, ly) `lz` lifts up aimed at it, so its beam sweeps across what lies
between (security's grid). Answers the laser's cue (toggled when fired).

## pulse_wave

A wave running along `beams` every `period` seconds: each beam in turn,
`step` seconds after the last, goes off and comes back on two steps later
(a timer and a relay chain, as security's grid pulses).
