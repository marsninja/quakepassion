# q3tourney4

Prefabs drawn from Quake III's q3tourney4, Vertical Vengeance: a gothic
tower of three floors stacked one over another, fifteen lifts apart, joined
by stairwells, shafts climbed by jump pads and an atrium through all
three to a high roof, its rooms parted by doors that slide aside as a body comes up to
them, torches flaring on timers. Quake III's arenas hold no foes of their
own; q3tourney4's are wizard, ogre, shambler. Raised in q3tourney4's own
palette.

- `TowerBase`: the start. The tower's ground floor, the next over it: a
  stairwell up one wall and a shaft at the far end with a pad up through
  it (which side each by the seed). Taking the stair wakes the floor above.
- `ClimbShaft`: a tall shaft, ledges on alternating walls one over
  another, each thrown up to by a pad from the one below; drops back down
  from the lower two, a pad back down across from the top one.
- `StackedHalls`: three halls stacked exactly, a flight up one wall from
  the first to the second and back along the other to the third (which
  wall first by the seed), each floor parted from its back room, where
  the ways on are, by a door that slides aside.
- `TowerCore`: the hub. An atrium up through all three floors, galleries
  round it on each, a stairwell up to the first gallery, a lift to the
  second, a pad from the atrium's floor up to the first and one across
  the atrium from the first to the second; the mega health up top.
- `TopVault`: the key room. The key on the third floor, a stair up to the
  second, a pad up a shaft to the third, a door before the key; taking it
  opens the closets below, a teleporter back down.
- `TowerTop`: the end (or a gate, the door a key's). A hall, the tower's
  last room, the way out on its roof up a pad (and by the seed a stair).

## STOREY

Lifts from one of the tower's floors to the next.

## TOWER_FOES

A foe for q3tourney4's stretches.

## torch

A torch flaring now and then at (x, y), `z` lifts up (the original's
timers).

## door_wall

A wall across a floor at the cell line x0..x0+1, from the side wall at
y 1 to the one at y wide - 1, from lift z up to the floor over it, with a
sliding door in it at the cells y0..y0+4 (sliding +y into the wall).

## TowerBase

The start: the ground floor, the next over it, a stairwell and a shaft
with a pad up through it.

## TowerBase.rise

Halfway up the stair, the floor above stirs.

## ClimbShaft

A tall shaft, ledges on alternating walls one over another, each thrown
up to by a pad from the one below.

## ClimbShaft.rise

The ledges: the first and third on one wall, one over the other,
the second on the other wall between them.

The pads: the floor up to the first, the first across to the
second, the second across to the third.

Drops back down off the first two ledges' ends.

From the top ledge, a pad back down across to the second.

On the second ledge, the top one's guard comes to its edge.

## StackedHalls

Three halls stacked exactly, flights up between them, each parted
from its back room by a sliding door.

## StackedHalls.rise

The two floors over the first, each with its flight's well.

Each floor's back room behind a wall with a sliding door.

What each floor holds.

At the first flight's head, the top floor stirs.

## TowerCore

The hub: an atrium up through three floors, galleries round it, a
stairwell, a lift, pads up the atrium and across it.

## TowerCore.rise

The galleries round the atrium: the first floor's with a well for
its stair, the second's (round a wider opening) for its lift.

The pads: from the atrium's floor up to the first gallery, and
from the first gallery's lip across the atrium to the second.

Thrown up the atrium, the top gallery's guard comes on.

## TopVault

The key room: the key on the third floor, a stair to the second, a pad
up a shaft to the third, a sliding door before the key.

## TopVault.rise

The key behind a sliding door at the third floor's near end.

## TowerTop

The end (or a gate): a hall, the tower's last room, the way out on its
roof up a pad (and a stair by the seed).

## TowerTop.rise

The roof over the room's far part, a shaft through it with a pad.

## Q3TOURNEY4_STRETCHES

q3tourney4's stretches: [name, role].

## make_q3tourney4

One of q3tourney4's stretches by its name.
