# train

Prefabs drawn from Quake II's train, the Lost Station: a station sunk deep
in rock, platforms beside a track bed, a tunnel the track runs down with
walkways either side, a chasm crossed only by a riding car, a great lift
up a shaft a station high, a concourse on three levels joined by lifts,
turrets in a hall whose door is opened elsewhere, the key in a signal box
up a stair. Raised in train's own palette.

- `StationPlatform`: the start. A platform beside a deep track bed sunk
  across the hall, sumps deeper still in the bed either side of a
  footbridge over it, a signal gantry over the bed up a stair; parasites appear in the bed as the player crosses and a stash is
  hidden behind a panel shot open.
- `TrackTunnel`: a tunnel, the track bed deep down its middle and a
  walkway either side, water in a sump in the bed with sharks, a
  footbridge over it; guards appear on the far walkway.
- `TrainChasm`: a chasm between two platforms crossed only by a car riding
  to and fro over it (started by a button in some seeds); a lift up out of
  the chasm's floor to the near side; guards appear on the far platform as
  the car sets off.
- `GreatLift`: a shaft a station high, a pool at its foot; a lift (or two)
  from the floor to a landing at the top, ledges on the walls on the way
  up, a vent's wind throwing a body up to one; a drop from the landing
  back into the pool.
- `Concourse`: a concourse on three levels, a lift from each to the next;
  ways on from every level (a hub); guards appear on the upper levels as
  the player rides up.
- `BlasterHall`: a hall of turrets: plates in its floor set the blasters in
  its walls firing; its far door ("Access denied") is opened by a button
  in a control room up a stair, over the hall.
- `ServiceWarren`: small rooms in a grid between the platforms, each a step
  from its neighbours, a flooded sump in one, guards in the others.
- `SignalBox`: the key room. The key in a signal box up a stair along the
  wall; taking it opens the closets on the floor and brings guards in.
- `StationExit`: the end. A door (a key's, as a gate) onto a platform over
  a track bed, the way out at its end; guards appear in the bed.

## blaster

A blaster set in a wall at (x, y), `z` lifts up, firing the way
`direction` goes when `cue` fires, sparks with it.

## StationPlatform

The start: a platform beside a deep track bed, a footbridge over it, a
signal gantry over the bed.

## StationPlatform.rise

The track bed across the hall's middle, x-long, rails in it.

Sumps deep in the bed either side of the footbridge.

The footbridge over the bed.

The signal gantry: a slab at eight lifts across the far end of the
hall over the bed, up a stair along the +y wall.

Crossing the footbridge, parasites appear in the bed.

## TrackTunnel

A tunnel, the track bed deep down its middle and a walkway either side,
water in a sump in the bed, a footbridge over it.

## TrackTunnel.rise

The sump in the bed's middle, deep, sharks in it, steps out of it.

Steps down into the bed at either end, a footbridge over the sump.

The service gallery along the +y wall over the walkway, up a stair
from the walkway's near end.

Crossing the footbridge, guards appear on the far walkways.

## TrainChasm

A chasm between two platforms crossed only by a car riding over it, a
lift up out of its floor to the near side.

## TrainChasm.rise

The platforms' lips: slabs out over the chasm's edges.

A stream down the chasm's floor.

The car: four cells square, riding from the near lip to the far.

The lift up out of the chasm to the near platform, clear of the
car's lane.

## GreatLift

A shaft a station high, a pool at its foot, a lift (or two) from the
floor to a landing at the top, ledges on the way up, a drop from the
landing back into the pool.

## GreatLift.rise

The landing at the top along the +x wall, and the pool below its
lip.

The lift: a plat from the floor to the landing, by the -y wall; a
second by the +y wall in some seeds, slower.

Ledges on the walls on the way up, a stash on one, the wind of a
vent on the floor throwing a body up to the lowest.

Riding up, guards appear on the landing; flyers circle the shaft.

## Concourse

A concourse on three levels, a lift from each to the next.

## Concourse.rise

The first level: a mezzanine over the floor's far two-thirds, a
well cut through it.

A pool on the floor under the well.

The station's offices under the far end of the first level.

The second level: a gallery across the far end.

Riding up, guards appear on the levels above.

## BlasterHall

A hall of turrets, plates in its floor setting the blasters in its walls
firing; its far door opened by a button in a control room up a stair.

## BlasterHall.rise

The control room: a slab along the -y wall over the hall, up a
stair from the near end, the button on its back wall.

A bridge across the far end to a gallery along the +y wall, over the
plates and the turrets.

The plates down the hall, each setting the blasters in the +y wall
off a moment later.

Pressing the button brings guards in on the hall floor.

## SignalBox

The key in a signal box up a stair along the wall; taking it opens the
closets on the floor and brings guards in.

## StationExit

The end: a door onto a platform over a track bed, the way out at its
end.

## StationExit.rise

The track bed along the platform, its lip a slab out over it.

## warren_floor

The floor of a warren's room in column `col`, row `row`: one lift apart
from each of its neighbours.

## ServiceWarren

A service warren between the platforms: small rooms in a grid, each a step
from its neighbours, a walk along one side of each with the ways through; a
flooded sump in one, offices with a guard or a store in the others.

## ServiceWarren.rise

The ways through: along each row by the walk at the room's +y side,
always; between the rows at least once in each, more in some seeds.

The sump: the second room of the first row flooded but for its walk,
a stair up out of it onto the walk, a store at its foot.

Foes about the rooms; a touch in the middle wakes those beyond.

## TRAIN_STRETCHES

train's stretches: [name, role].

## make_train

One of train's stretches by its name.
