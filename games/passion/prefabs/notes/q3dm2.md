# q3dm2

Prefabs drawn from Quake III's q3dm2, House of Pain: a gothic house on
two floors, its upper halls and walks standing over the lower ones half a
storey down, a great door twelve lifts high at its gate, stairs and lifts
between. Quake III's arenas hold no foes of their own; q3dm2's are
knight, zombie, hell_knight. Raised in q3dm2's own palette.

- `PainGate`: the start. A vestibule behind the great sliding doors, a
  ledge beyond over a hall half a storey down, a stair down one wall or
  a lift, and a walk along the other wall over the hall (or none); ways on
  from the ledge, the walk and the hall's floor.
- `PainLifts`: a hall, a balcony across its far end over an undercroft,
  ridden up to by lifts at its corners, by a lift and a stair, or by a
  lift and a gallery back along a wall; ways on from the balcony and the
  floor under it.
- `PainPit`: the hub. A deep pit hall under walks along both sides and a
  bridge across, a stair down from the near floor, a ramp up the far side
  or a lift; the armor on the pit's floor; ways on from the walks and the
  pit.
- `PainHalls`: two halls one over the other, the upper's floor slotted to
  look down, stairs between at both ends (or a stair and a lift); ways on
  from both.
- `PainCells`: the key room. A cell block open to the sky: an aisle between
  two rows of cells, galleries on the rows' roofs joined by a catwalk across
  the aisle (spikes fire along it), climbed by a stair, a lift or a jump pad,
  the key on the warden's platform across the aisle's far end; taking it
  lets out what the shut cells hold.
- `PainAltar`: the end (or a gate). A ledge over a sanctum, balconies down
  its walls, a stair, a drop or a lift down to the altar the way out
  stands on; touching the sanctum's floor brings a foe in behind and wakes
  the balconies.

## Q3DM2

The height of the cell block's roofs, its galleries' floor: over the
cell doors risen into the rock above them.

## Q3DM2_FOES

A foe for q3dm2's stretches.

## PainGate

The start: the great doors, a ledge over a hall half a storey down, a
stair or a lift down, a walk along a wall over the hall.

## PainGate.choose

The walk runs along the wall the stair does not (0 none, 1 -y,
2 +y).

## PainGate.rise

The ledge, and the vestibule's wall with the great doors in it.

Down from the ledge.

The walk along a wall over the hall, from the ledge to the far wall.

What waits in the hall below wakes as the player comes to the
ledge's rim.

## PainLifts

A hall, a balcony across its far end over an undercroft, ridden up to by
lifts at its corners, by a lift and a stair, or by a lift and a gallery.

## PainLifts.rise

The +y corner's lift is always there.

A gallery back along the -y wall from the balcony, its near end
an rim to drop from.

The balcony's guards wake as the player steps onto a lift.

## PainPit

The hub: a deep pit hall under walks along both sides and a bridge
across, a stair down from the near floor and a ramp or a lift up.

## PainPit.rise

The near floor, and the walks along both sides over the pit.

Down into the pit and back up: the near stair, the far ramp, or
both; a lift by the +y walk now and then.

The walks' inner edges to drop from, into the pit.

What lies in the pit wakes as the player comes to its rim; a
guard walks the -y walk.

## PainHalls

Two halls one over the other, the upper's floor slotted to look down,
stairs between at both ends (or a stair and a lift).

## PainHalls.rise

The upper hall's floor over the lower, then the holes in it: the
slot to look down by, and where the stairs come up.

The near stair, up the -y wall to the upper floor's near end.

The far stair up the +y wall, or a lift.

Pillars down the lower hall holding the upper floor.

The lower hall's foes wake a moment after the player looks down
through the slot.

## PainCells

The key room: a cell block open to the sky, an aisle between two rows of
cells, galleries on the rows' roofs joined by a catwalk spikes fire along,
the key on the warden's platform across the aisle's far end; taking it lets
out what the shut cells hold.

## PainCells.rise

The rows either side of the aisle, the galleries on their roofs,
and the warden's platform across its far end.

How the galleries are reached: a stair up the aisle to the -y
gallery (cut off from the platform, so the catwalk must be crossed),
a lift to the +y gallery, or a jump pad to the -y gallery.

The catwalk across the aisle, spikes firing along it.

The cells in both rows: every other one shut until the key is
taken, what stands open holding supplies.

The upper tier: stalls along the galleries' outer walls, roofed by
the sky, the gallery in front of them to walk.

Edges to drop from, back into the aisle.

## PainAltar

The end (or a gate): a ledge over a sanctum, balconies down its walls,
a stair, a drop or a lift down to the altar the way out stands on.

## PainAltar.rise

The balconies' edges to drop from.

The altar, two steps up, the way out on it.

Touching the sanctum's floor brings a foe in behind, out of a
closet sealed under the hall, and wakes the balconies.

## Q3DM2_STRETCHES

q3dm2's stretches: [name, role].

## make_q3dm2

One of q3dm2's stretches by its name.
