# hangar1

Prefabs drawn from Quake II's hangar1, the Outer Hangar: an apron under
the sky by a deep basin, a flooded sump swum through under its dividing
wall, the hangar bay round a docked ship, a laser tunnel under a vent
duct, the control room over its tank, the bay door closed to leave.
Raised in hangar1's own palette.

- `HangarApron`: the start. An apron under the sky, a deep basin along one
  side where flippers patrol under a gantry, landing pads, the bay's face
  at the far end with a balcony up a stair. The help computer gives the
  mission (hangar1's two objectives); guards come out on the balcony as
  the player crosses; infantry patrol; a stash in the stair's side.
- `FloodedSump`: a sump flooded deep under the open sky, a wall across it
  that a body swims under, a shelf in its bed, flippers in both halves; a
  catwalk over the water through a hatch high in the wall, up a lift.
- `BayHangar`: a hub. A ship docked on struts in a great bay, a gantry
  round the walls up a tall lift and a stair, offices under it, bridges from
  it onto the ship's back, a crane riding the roof.
- `LaserTunnel`: a tunnel whose lasers switch on and off on a timer, its
  floor in sections a sill apart, a vent duct over it reached by an updraft
  or a lift.
- `HangarControl`: the key room. A control deck over a tank of water, the
  key on the deck up a stair; taking it opens the closets.
- `BayDoor`: the end. A door (a key's, as a gate), the bay, its great door
  open on the sky: the switch on the control platform closes it (hangar1's
  "Close main hangar bay door"), the blasts go off, the floor shakes and
  the way out opens.

## HANGAR1_FOES

hangar1's foes: infantry and gunners, hovers, a tank deeper in; flippers
in the water.

## closing_door

A door that closes when its cue fires: Quake II's START_OPEN func_door
drawn shut in the cells x0..x1, y0..y1, z0..z1, waiting slid aside into
the rock the way `direction` goes (0 +x ... 3 -y).

## HangarApron

The start: an apron under the sky by a deep basin, the bay's face at its
far end.

## HangarApron.rise

The deep basin along the low wall, a gantry over it, a lift up.

The bay's face: a balcony along the far wall, its stair.

Landing pads on the apron, steps up each.

A control bridge high across the apron from the balcony, a lift
at its near end.

A store under the balcony, its shutter raised by the switch beside
it on what waits inside.

## FloodedSump

A sump flooded deep, a wall across it that a body swims under.

## FloodedSump.rise

The flood, the far ledge and the steps up to it from the water.

The wall across the sump, the way under it four lifts high.

A shelf of the bed in the far half, clear of the way under the wall.

A catwalk along the high wall over the water, through a hatch
high in the wall, out over the far ledge to drop from.

A fan's intake in the far half's floor, that hurts who swims to it.

Swimming in brings the far half's flippers out.

## BayHangar

A ship docked on struts in a great bay, a gantry round the walls,
bridges onto the ship's back.

## BayHangar.rise

The ship on its struts, its back a lift under the gantry.

The gantry round the walls, bridges from it onto the ship's back.

Up to the gantry: a tall lift in a corner, a stair in some seeds.

Offices under the gantry along both long walls, breaking up the
floor under it; stores and a crew's lockers in them.

The crane riding the roof.

The bay's floor doors open from the controls on the gantry.

## LaserTunnel

A tunnel whose lasers switch on and off on a timer, a vent duct over
it.

## LaserTunnel.rise

The vent duct along the high wall, a lift up at its near end, and
the draught that throws a body up into it.

The tunnel's floor in sections, a sill a lift high to every other
one, each fence standing where they meet.

The lasers across the tunnel, switched on and off by the timer.

## HangarControl

The key room: a control deck over a tank of water, the key on the
deck.

## HangarControl.rise

The tank of water in the floor, the deck over the far end.

The deck's gate, raised by the switch on the wall by the way up.

A block in the near corner, a stash behind a panel in it.

## BayDoor

The end: a door, the bay with its great door open on the sky; the
switch closes it and opens the way out.

## BayDoor.rise

The sky beyond the great door, over a sill too high to climb.

The control platform, its stair; the switch.

The crane catwalk across the bay, a lift up to it from the
control platform.

The way out beyond the far wall, its door opening behind.

## HANGAR1_STRETCHES

hangar1's stretches: [name, role].

## make_hangar1

One of hangar1's stretches by its name.
