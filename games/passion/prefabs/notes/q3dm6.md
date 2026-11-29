# q3dm6

Prefabs drawn from Quake III's q3dm6, The Camping Grounds: a tower of
stone stairs and ledges over a yard, a stone bridge over a sunken court,
camping spots high up thrown up to by jump pads. Quake III's arenas hold
no foes of their own; q3dm6's are ogre, army, demon1. Raised in q3dm6's
own palette.

- `CampingTower`: a tower, a stair winding up its inside walls between
  its foot and a deck high on one wall, climbed or come down by the dice;
  a jump pad in its foot may throw a body up onto the stair's middle.
- `CampingYard`: the hub. An open yard, two towers standing in it thrown
  up to by jump pads from the ground, a pad from the lower tower's top
  across to a high ledge along the far wall, a stair from the higher
  tower's top up to the ledge too (q3dm6's pads up to its camping
  spots); a balcony over the way in may be thrown up to by a pad of its
  own; ways on from the ground and the ledge.
- `StoneBridge`: a sunken court, terraces at either end, a stone bridge
  across it from terrace to terrace, stairs down into it, a pad up onto
  the bridge from the court, now and then a pool under the bridge and a
  walkway high along one wall; ways on from the terraces, the court and
  the walkway (a hub as well).
- `LowerHall`: the start. A long hall under the grounds, columns down its
  open side, a gallery along one wall over the aisle, climbed by a stair
  beside it or thrown up to by a pad; its guards wake as the player sets
  out up.
- `RailLedge`: the railgun on a ledge high along a far wall over an
  undercroft, thrown up to by a pad or climbed by two flights; now and then
  a teleporter on the ledge back to the near end.
- `QuadChamber`: a hole in the floor drops a body into a chamber under it,
  the quad on a plinth; a pad throws it back up through the hole (or a
  teleporter sends it); now and then a button down there opens the ways on
  above.
- `CampingVault`: the key room. Tiers stepping up the far end, thrown up to
  tier by tier by pads or climbed by stairs, the key on the top one;
  taking it opens the closets on the floor.
- `CampingGate`: the end (or a gate). A door (a key's) into a court, the way
  out on a tier up a pad or two stairs, a gallery whose campers wake as the
  player comes in.

## CampingTower

A tall tower, a stair winding up round its walls between its foot and
a deck high on one wall; a pad may throw a body up onto the stair.

## CampingTower.choose

A pad in the foot throws a body up onto a step half way up that
lies along a wall (not at a corner).

## CampingTower.rise

The pad three cells in from the step's inner edge, throwing a
body over it onto the step.

What stands in the foot, in the corner away from the pad.

## CampingYard

An open yard, two towers in it reached by jump pads, a pad from the
lower one's top to a high ledge along the far wall, a stair from the
higher one's top up to the ledge, a balcony over the way in now and then;
ways on from the ground and the ledge.

## CampingYard.rise

The lower tower and its pad from the ground on its south side.

The higher tower, and its pad from the ground.

The ledge along the far wall, and the stair up to it from the
higher tower's top.

From the lower tower's top, a pad across to the ledge.

No railings where the pads throw a body over an edge or land it.

The balcony over the way in, a camping spot thrown up to by its own
pad.

## StoneBridge

A sunken court, terraces at either end, a stone bridge across from one
to the other, stairs down into the court, a pad up onto the bridge; a pool
under it and a walkway high along a wall now and then.

## StoneBridge.rise

The bridge from terrace to terrace, four cells wide, its ends
unrailed.

The stairs down into the court, both along the south wall.

The pad up onto the bridge's middle from the court.

A pool under the bridge's far half, steps out at both ends.

The walkway high along the north wall, up a stair on the near
terrace, to a way on in the far wall.

## Q3DM6_FOES

A foe for q3dm6's stretches.

## LowerHall

The start: a long hall under the grounds (q3dm6's lower halls), columns
down its open side, a gallery along one wall over the aisle under it,
climbed by a stair beside it or thrown up to by a jump pad; ways on from
the floor and the gallery.

## LowerHall.rise

The gallery, a deck four cells deep over the aisle along its wall.

A pad on the floor three cells out from the gallery's edge.

A stair beside the gallery, its steps floating over the floor.

A stretch of the gallery's edge unrailed, to drop from.

Columns down the open side.

The gallery's guards wake as the player sets foot on the way up.

## RailLedge

A tall room, the railgun on a ledge high along its far wall (q3dm6's
rail ledges), thrown up to by a jump pad or climbed by two flights; the
undercroft under the ledge; ways on from the ledge and the floor.

## RailLedge.rise

The ledge, two lifts deep, the undercroft open under it.

Up the -y wall to a landing, then along the ledge's face.

A stretch of the ledge's edge unrailed, to drop back from.

A teleporter on the ledge sends a body back to the near end.

The ledge's campers wake as the player starts up.

## QuadChamber

A chamber under the grounds' floor (q3dm6's quad area): a hole in the
floor drops a body into it, the quad on a plinth down there; a jump pad
under the hole throws a body back up through it (or a teleporter sends it
up); now and then a button down there opens the ways on above.

## QuadChamber.rise

The hole in the floor over the chamber, open on its near side to
drop through.

The quad on its plinth in the chamber's far corner.

The way back up: a pad under the hole throwing a body up over its
far edge, or a teleporter in a corner up to the floor above.

What waits below wakes as a body lands; the button down there (when
barred) opens the ways on above.

## CampingVault

The key room: tiers stepping up the far end (q3dm6's tiers joined by
jump pads), the key on the top tier, thrown up to tier by tier or climbed
by stairs; taking it opens the closets on the floor.

## CampingVault.rise

The lower tier over the floor's far end, the upper over its far
wall; the floor runs on under both.

The upper tier's edge open to drop from.

The key on the top tier; taking it opens the closets below.

## CampingGate

The end (or a gate): a door (a key's, as a gate) into a court, the way
out on a camping tier at its far end thrown up to by a jump pad or up two
stairs, a gallery along one wall whose campers wake as the player comes
in.

## CampingGate.rise

The tier at the far end, the floor running on under it.

The gallery high along one wall, its campers woken as the player
comes through the door.

## Q3DM6_STRETCHES

q3dm6's stretches: [name, role].

## make_q3dm6

One of q3dm6's stretches by its name.
