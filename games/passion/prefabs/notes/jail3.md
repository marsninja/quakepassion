# jail3

Prefabs drawn from Quake II's jail3, the Security Complex high in the
mountains: a checkpoint barred by yellow lasers, ledges switching back up
a cliff under the sky, a core of two rings of walkways round a shaft, the
security pyramid whose control opens its chamber, a tram shaft with a
stair winding round it, the key in a cage a button opens. Raised in
jail3's own palette.

- `Checkpoint`: the start. A hall, a booth raised by one wall up steps, a
  barrier across the far end whose gate is barred by lasers (or shut) until
  the booth's console is used; a walkway along the far wall over the floor;
  pipes drip; guards appear beyond the barrier as it opens.
- `CliffRamps`: a cliff under the sky climbed by ramps switching back along
  its ledges, an overhang over the floor at the top to drop from, a lift
  now and then; a cave in the cliff's foot breaks open on a stash; snipers
  appear on the ledges as the player starts up.
- `ComplexCore`: a shaft through a room down to a pit, a walkway round it
  on the floor and a ring high up, both shut across by bulkheads with gates
  over sills, stairs (or a lift) between; pipes drip, a vent in the pit breaks
  open on a stash; guards appear on the ring. Ways on from both (a hub).
- `SecurityPyramid`: a stepped pyramid in a hall, a stair cut up its face
  to the control on its top, which opens its chamber below; inside, the
  switch that opens the ways out. Guards appear on the tiers.
- `TramShaft`: a deep shaft, a tram riding up and down its middle and a
  stair winding round its walls to a landing at the top; what waits below
  wakes as the player reaches the top.
- `ButtonCage`: the key room. The key on a dais in a cage, a button on the
  wall (or a shot one high up) that raises its gate; taking the key opens
  the closets and switches on lasers.
- `ComplexExit`: the end. A door (a key's, as a gate) out onto the mountain
  under the sky: three lanes between ribs of rock, along the middle one to its
  far end, back up the second by a stair or a lift called down, over the
  middle one by a bridge and up the third to the way out on a landing.

## JAIL3_FOES

jail3's foes: infantry and gunners, flyers in the open, gladiators and
a tank deeper in.

## Checkpoint

The start: a hall, a booth raised by one wall, a barrier across its far
end barred by lasers.

## Checkpoint.rise

The booth along the south wall up steps, a parapet along its edge,
a console at its far end.

The barrier across the far end, its gate in the middle.

The walkway along the north wall over the floor, up a stair at the
near end, to the barrier.

The booth's console: lasers across the barrier's gate it shuts
off, or a gate it raises.

Up the booth's steps, guards appear on the walkway.

## CliffRamps

A cliff under the sky climbed by ramps switching back along its
ledges, an overhang at the top.

## CliffRamps.rise

Three ledges stepping back up the cliff (the north wall), each a
band deeper than the one below; a ramp up to each from the one
below, switching back.

The overhang: the top ledge thrust out over the floor at the near
end, its edge to drop from.

Now and then a lift from the floor to a deck by the overhang,
called down.

A cave in the cliff's foot behind rock that breaks: a stash.

Starting up, snipers appear on the ledges.

## ComplexCore

A shaft through a room down to a pit, a walkway round it on the floor
and a ring high up, stairs between.

## ComplexCore.rise

The shaft in the middle, a pit far down with a floor, a stair down
its side.

A vent in the pit's wall behind a grate that breaks: a stash.

The upper ring: a walkway five cells wide round the walls.

Up to it: a stair on the west along the walkway's inner edge, and
on the east another stair or a lift called down.

Bulkheads across the floor's walkway, and across the ring over it,
each with a gate over a sill.

Coming to the shaft's rim, guards appear on the ring; pipes drip
into the pit.

## SecurityPyramid

A stepped pyramid in a hall, a stair cut up its face to the control on
its top, its chamber below.

## SecurityPyramid.rise

The pyramid: three or four tiers, each two cells in from the one
under it.

A stair up its near face from the floor to the top, cut into the
tiers, each step three lifts thick.

Its chamber: a room inside under the upper tiers east of the stair,
its door on the far face.

The control on the top: a console whose button opens the chamber.

In the chamber, the switch that opens the ways out.

Pipes laid across the aisles either side of the pyramid, stepped
over.

Climbing, guards appear on the tiers; opening the chamber, more
behind the pyramid.

## TramShaft

A deep shaft, a tram riding its middle, a stair winding round its
walls to a landing at the top.

## TramShaft.choose

Where the winding stair lands at the top: on the ring's east side,
a deck from there to the east wall.

## TramShaft.rise

The stair winding up the inside walls of the shaft's square, from
its near corner, to a landing at the top; a deck on from it.

The tram riding up and down the middle.

Reaching the top, guards below wake and come.

## ButtonCage

The key room: the key on a dais in a cage of bars, a button that opens
it.

## ButtonCage.rise

The dais at the far end, the cage of bars round a pedestal on it,
the key on the pedestal; a button on the side wall (or a shot one
high on the far wall) opens the cage.

The cage: bars on three sides that do not open, a gate of bars
across its front that rises.

## ComplexExit

The end: a door out onto the mountain, three lanes between ribs of rock
climbed in a switchback, the way out on a landing at the top.

## ComplexExit.rise

The ribs of rock between the lanes; the middle lane opens at its far
end into the second (+y) lane.

Back along the second lane up to its first landing, by a stair or a
lift called down at the far end and a walk back along the lane.

The bridge over the middle lane by the door's wall, through both
ribs, to the third (-y) lane.

The third lane rock up to the bridge's height, then a stair the
lane's whole width to the landing and the way out.

Coming in, guards appear along the lanes; pipes drip.

## JAIL3_STRETCHES

jail3's stretches: [name, role].

## make_jail3

One of jail3's stretches by its name.
