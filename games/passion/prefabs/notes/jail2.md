# jail2

Prefabs drawn from Quake II's jail2, the Detention Center: a reception
hall under a guard post and a gallery, cells in two tiers behind bars, a
drain hall over deep water, the laser control over its corridor, the
security complex round a sunken control pit, the key in an observation
room over an interrogation cell, the processing room's great gate out.
Raised in jail2's own palette.

- `Reception`: the start. A hall, a guard post raised in its middle up
  steps, a gallery along one wall up a stair (or a perch for snipers); a
  checkpoint of lasers before the far gates that the post's console shuts
  off, now and then. Guards appear on the gallery as the player leaves the
  doors.
- `CellTiers`: an atrium, cells along both walls on two tiers, walkways
  over the lower cells up a stair at the far end (or one at the near end
  alongside a walkway), a bridge across between them now and then. Some lower cells are
  barred, each by a button on its wall (jail2's toggled bars); reaching a
  walkway opens upper cells and brings guards to the other.
- `DrainHall`: a hall round a deep drain of water, a walkway across it, a
  gallery along one wall up a lift or a stair that rises when its switch
  high on the far wall is shot (jail2's stair of doors); a grate under the
  water breaks on a stash. Ways on from the floor and the gallery (a hub).
- `LaserControl`: a corridor shut across by walls whose gates are fenced by
  lasers, under a control balcony up a lift (or a lift called down); the
  control on the balcony shuts the fences and guards come up the corridor.
- `SecurityComplex`: a hall round a sunken control pit, offices on a
  mezzanine along one wall up a stair; the console in the pit (or in an
  office) opens the gates out; guards appear in the offices as the player
  goes down into the pit.
- `Observation`: the key room. An observation room over an interrogation
  cell up a lift or a stair, a window over the hall; the key on its
  console; taking it opens the closets along the near wall and the cell's
  bars, and switches on lasers across the hall.
- `Processing`: the end. A door (a key's, as a gate), a processing room
  barred by a great gate raised from a balcony (or from a console by the
  wall), the way out beyond it.

## JAIL2_FOES

jail2's foes: infantry and gunners, medics among them, berserkers,
gladiators and a tank deeper in.

## Reception

The start: a hall, a guard post in its middle, a gallery along a wall.

## Reception.rise

The guard post, steps up its near face, pillars at its corners and
a console on it.

The gallery along the north wall: up a stair at the near end, or a
perch for snipers.

The checkpoint: lasers across the hall before the far gates, shut
off by the post's console.

Leaving the doors, guards appear on the gallery.

## CellTiers

An atrium, cells along both walls on two tiers, walkways over the
lower cells, some cells barred.

## CellTiers.choose

The ways out on the walkways, past the last of the upper cells.

## CellTiers.rise

The walkways along both walls, a slab over the lower cells and the
aisle before them; cell walls on both tiers.

Up: a stair at the far end to a landing joining the walkways, or
one at the near end alongside the north walkway.

The lower cells' floors a step over the aisle, and a wall across the
atrium's floor, a gate through it over a sill.

Barred cells below, each opened by the button on its wall: a
prisoner turned loose, or a stash.

Reaching a walkway opens upper cells: guards come out, and more
appear on the other walkway.

## DrainHall

A hall round a deep drain of water, a walkway across it, a gallery up
a lift or a stair that rises when its switch is shot.

## DrainHall.rise

The drain: a deep pool in the floor's middle, steps out at both
ends, a walkway across it a lift over the water.

A drain under the water in its far wall, behind a grate that
breaks (or open): a secret.

The gallery along the north wall; up a lift at its near end, or a
stair that rises out of the floor when the switch high on the far
wall is shot.

Halfway over the walkway, guards appear on the gallery.

## LaserControl

A corridor fenced by lasers under a control balcony up a lift.

## LaserControl.rise

The control balcony over the corridor's near end, a lift beside
it (or one called down from below).

Called down by a post's button at its foot, or by one on the wall
beside it.

The fences of lasers across the corridor beyond: each across a gate
in a wall, over a sill.

The control on the balcony's back wall shuts the fences; guards
come up the corridor.

Riding up, guards appear on the balcony.

## SecurityComplex

A hall round a sunken control pit, offices on a mezzanine along one
wall; the console opens the gates out.

## SecurityComplex.rise

The control pit, four lifts down, stairs into it at two corners,
consoles in its middle.

The mezzanine along the north wall, offices on it, a stair up at
its near end.

Walls across the floor either side of the pit, a gate over a sill
through each, so the pit's sides are rooms of their own.

The console that opens the gates out: in the pit, or on the back
wall of the farthest office.

Going down into the pit, guards appear in the offices.

## Observation

The key room: an observation room over an interrogation cell, the key
on its console.

## Observation.rise

The observation room on a floor over the far end; under it the
interrogation cell behind bars; its front wall a window over the
hall, its door at the side.

The console with the key; taking it opens the closets along the
near wall and the cell's bars, switches on lasers across the hall,
and the objective moves on.

## Processing

The end: a door, a processing room barred by a great gate, the way out
beyond.

## Processing.rise

The great gate across the room, eight cells wide in a wall to the
roof.

Its switch: on a balcony along the south wall up a stair, or on a
console by the wall.

Benches.

Coming in, guards appear on the balcony (or before the gate);
raising the gate, charges go off beyond it.

## JAIL2_STRETCHES

jail2's stretches: [name, role].

## make_jail2

One of jail2's stretches by its name.
