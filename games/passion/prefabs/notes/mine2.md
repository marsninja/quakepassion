# mine2

Prefabs drawn from Quake II's mine2, the Borehole: workings stacked
storey over storey round the mine's elevator, a borehole stairwell
falling flight under flight, ore buckets over a channel of lava, the
mine machinery that two switches set going, the key at the bottom of a
flooded sump, the elevator shaft down to the way out. Raised in mine2's
own palette.

- `ElevatorStation`: the start. Three storeys over each other, the lowest
  flooded either side,
  round an open shaft, the mine's elevator riding between them (mine2's
  trigger_elevator cage), stairs between the storeys (some, or none);
  guards on the lower storeys come out as the player reaches them, one
  walks the middle storey round the shaft; a panel on a pump breaks open
  on a stash (the secret). Ways on from every storey.
- `BoreholeStair`: the borehole: a stairwell falling flight under flight
  round an open middle, three or four flights deep, a sump of water at its
  foot; each landing's foes come as the player reaches the one above; a
  way out at a landing partway and at the foot.
- `ConveyorWorks`: a channel of lava, ore buckets riding across it (set
  going by a switch, or running), a catwalk along the wall over it all to
  a way out high up; guards on the far side come as the buckets start.
- `MachineHall`: a hall of two storeys, a lava trench along one wall with
  an ore cart in it, a booth over the trench and a catwalk to the upper
  storey; the machinery is inoperative until both its switches are thrown
  (mine2's counter of two buttons): then the ways on open, the cart runs,
  sparks fly and guards come (a hub).
- `FloodedSump`: the key on the floor of a flooded sump split by a
  walkway; taking it opens the closets round it; something swims in it.
- `ShaftBottom`: the end. A door (a key's, as a gate), the elevator shaft
  and its cage down to the way out at its foot ("Return to elevator
  shaft").

## MINE2_FOES

mine2's foes: shotgun guards and gunners, berserkers, gladiators
deeper in.

## ElevatorStation

Three storeys round an open shaft, the elevator riding between them.

## ElevatorStation.rise

The storeys' floors, each a slab over the one below, the shaft open
through them and a well over each stair.

The elevator, riding from the foot to the top and back.

A call switch on each storey, on a column by the shaft, sets it
going.

The bottom storey flooded either side of the shaft, walked round.

A pump on the bottom storey, a stash behind a panel on it.

Reaching each lower storey (by the cage or the stairs) brings its
guards out.

## BoreholeStair

The borehole: a stairwell falling flight under flight round an open
middle, a sump at its foot.

## BoreholeStair.rise

The landings, west and east in turn, each a flight lower; the
flights between them along the south and north walls.

The sump of water in the middle of the foot.

Each landing's foes come out as the player reaches the one above.

## ConveyorWorks

A channel of lava, ore buckets riding across it, a catwalk along the
wall over it all.

## ConveyorWorks.rise

The catwalk along the north wall over the floors and the channel, a
stair up to it on the near floor.

The ore buckets riding across, each a floor flush with the banks.

The switch on the near bank sets the buckets going (when they wait
for it); the far side's guards come as they start.

A switch on each bank, so a body come down onto the far one
can start them too.

Up on the catwalk the gunners wake.

## MachineHall

A hall of two storeys, a lava trench with an ore cart, a booth over the
trench; the machinery runs once both its switches are thrown.

## MachineHall.rise

The upper storey over the hall's north half; the way up to it.

The lava trench along the south wall, the ore cart in it.

The booth over the trench, a catwalk from it to the upper storey.

The machinery: both switches open the ways on, run the cart, throw
sparks and bring guards.

Berserkers wake on the floor as the player comes in.

## FloodedSump

The key on the floor of a flooded sump split by a walkway.

## FloodedSump.rise

Steps up out of each half of it, along the walls away from the
walkway.

The walkway across the sump, and a gallery over the far end.

## ShaftBottom

The end: a door, the elevator shaft and its cage down to the way out.

## ShaftBottom.rise

The cage down the shaft, a perch over its foot.

The cage's arrival at the foot brings the guards out.

## MINE2_STRETCHES

mine2's stretches: [name, role].

## make_mine2

One of mine2's stretches by its name.
