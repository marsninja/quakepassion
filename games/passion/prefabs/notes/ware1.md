# ware1

Prefabs drawn from Quake II's ware1, the Warehouse (the Receiving
Center): a receiving floor where crates ride the belts, a conveyor hall
under catwalks, a crane bay, the freight elevator's shaft, the pit of
tracks the carts run in, the vault whose power cube sets off its alarms,
and the loading bay out. Raised in ware1's own palette.

- `ReceivingDock`: the start. A floor where crates ride a belt (along the
  wall or down the middle), an office deck along one wall on pillars, up
  a stair or a lift. The help computer gives the objective; guards appear
  on the deck as the player leaves the doors; one walks the belt; its
  motor sparks; a stack of crates breaks open on a stash (a secret); now
  and then the way on below is a shutter opened from the deck ("This door
  is opened elsewhere").
- `ConveyorHall`: two aisles either side of the belt that runs down the hall
  through a slot in the wall between them, crates riding it, a catwalk along a
  wall and a gantry across from it over the wall; up by a stair or a lift. A button on the catwalk opens the floor's way on
  (or not); guards appear on the gantry as the player tops the stair; a
  guard walks the floor; ways out on both floors (a hub).
- `CraneBay`: a tall bay, a gantry across it high up, a crane riding its
  rail with a crate; up by a stair turning up two walls or by a lift at the
  gantry's end; a loading pit sunk in the floor. Guards appear on the
  gantry; a stack of crates breaks open on a stash; ways out below and
  from the gantry's ends (a hub).
- `FreightShaft`: ware1's great freight elevator. A ledge over a deep
  shaft, the elevator started by a button on the ledge riding it up and
  down; a stair down the side wall to a gallery round the shaft (or a
  drop and a lift back up), a stair on down from the gallery. What waits
  at the bottom wakes as the player lands.
- `TrackPit`: the pit of tracks: carts run along its floor, its rails
  spark; a bridge over it is drawn out from a booth up a stair (or by
  shooting a button on the far wall); a catwalk crosses high over the pit
  to a way on above. Crossing sets off charges along the pit and brings
  guards in on the far side.
- `CubeVault`: the key room. The power cube (the key) on a tower in a
  vault, reached by a lift, a stair round the tower, or a bridge from a
  gallery; taking it sets off the alarms: a moment on, charges round the
  tower, a panel sparking, guards brought in about the vault.
- `LoadingBay`: the end. A door (a key's, as a gate), a bay where crates
  ride a belt along a dock, the way out on the dock up a stair or a lift;
  guards appear as the player comes in and the bay's charges go off as
  the player climbs onto the dock.

## WARE1_FOES

ware1's foes: soldiers and gunners, berserkers growing with the danger.

## ReceivingDock

The start: a receiving floor, crates riding a belt, an office deck.

## ReceivingDock.rise

The office deck along the far wall, on pillars over the floor.

Up to it: a stair climbing along the far wall, or a lift.

The belt: along the near wall, or down the middle of the floor,
crates riding it.

Crate stacks on the floor between, clear of the ways through.

The way on below, now and then a shutter opened from the deck.

Now and then a second switch on the wall under the deck: both
are wanted.

Leaving the doors, guards appear on the deck.

A guard walking the floor along the belt.

The stash in a stack of crates in the near corner, its face
broken open.

## ConveyorHall

A hall, crates riding a belt down it, a catwalk along a wall and a
gantry across over the belt.

## ConveyorHall.rise

The catwalk along the far wall, and the gantry across from it to
the near wall, both a slab over the floor.

The belt down the hall's middle, under the gantry.

The wall the belt runs through, up to the catwalk's height; the
aisles either side join only round its ends.

Up to the catwalk: a stair under its near end, or a lift at its
far end.

A button on the catwalk opens the way on below, now and then.

Now and then a second switch on the far wall below: both are
wanted.

Topping the stair (or the lift), guards appear on the gantry.

## CraneBay

A tall bay, a gantry across it high up, a crane riding its rail.

## CraneBay.rise

The loading pit, sunk in the near side of the floor, steps down
into it from its near end.

The gantry across the bay's middle, a crane riding its rail with a
crate over a body's head; up to it, a lift at its far end, or a
stair up the far wall and a walk along the near side's wall.

Called down by a button on the post at its foot.

A drop from the gantry's side by the near wall, for the way
back down.

Crates on the floor, clear of the stairs and the ways.

Now and then the bay's doors below are worked from a post on the
gantry.

Coming under the gantry, guards appear on it.

## FreightShaft

A ledge over the freight elevator's deep shaft: the elevator, a stair
down the side wall to a gallery round the shaft (or a drop and a lift
back), a stair on down.

## FreightShaft.rise

The gallery hangs nine lifts over the shaft's floor.

The ledge the way in opens on.

The freight elevator beside the ledge: a platform riding the
shaft up and down once the button on the ledge is pressed, in a
well flush with the floor below.

The gallery: arms along both side walls and a walk along the far
wall, a slab over the shaft's floor.

Down from the gallery's near arm to the floor, along the far
walk's foot.

A stair down the side wall from the ledge to the arm, each
step three lifts thick over the floor running under it.

A drop off the ledge's edge, and a lift back up beside it.

Now and then the way on below is shut, opened from the gallery.

Landing at the bottom wakes what waits there.

## TrackPit

The pit of tracks: carts running its floor, a bridge drawn over it, a
catwalk high over it to a way on above.

## TrackPit.rise

Steps up out of the pit to the near side, along the near wall
past where the bridge comes up.

The carts running the tracks along the pit's floor.

The rails spark now and then.

The bridge over it against the near wall, drawn out from the booth
at the catwalk's head, or by shooting a button on the far wall.

The catwalk along the far side wall, high over the pit, up a stair
on the near side; a landing at its far end, its edge to drop from.

Crossing sets off charges along the pit and brings guards in on
the far side.

## CubeVault

The key room: the power cube on a tower in a vault; taking it sets off
the alarms.

## CubeVault.choose

0 a lift, 1 a stair round the tower, 2 a bridge from a gallery.

## CubeVault.rise

The vault from the cell line y = 5 to the far wall; closets beyond
its near wall.

The tower in the vault's far half.

A lift up its near face, called down by a button beside it.

A stair up to a plinth along the tower's side, then up its
end onto the top.

A gallery along the far wall up a stair, a bridge from it to
the tower, the floor running on under both.

The cube on the tower's top; taking it sets off the alarms: a
moment on, charges round the tower, a panel sparking, the closets
along the near wall opening and guards brought in, and the
objective moves on.

## LoadingBay

The end: a door, a bay where crates ride a belt along a dock, the way
out on the dock.

## LoadingBay.rise

The dock across the far end, a belt along its back with crates
riding it, up a stair or a lift.

Called down by the button beside it.

Crates on the bay's floor.

Coming in, guards appear in the bay; on the dock, the bay's
charges go off.

## WARE1_STRETCHES

ware1's stretches: [name, role].

## make_ware1

One of ware1's stretches by its name.
