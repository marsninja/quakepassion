# q3dm7

Prefabs drawn from Quake III's q3dm7, Temple of Retribution: a great
temple on many levels, its galleries and balconies over its halls, a court
round a deep pit thrown out of by a jump pad, a well wound down to its
lowest floor, a door that opens as a body comes near and a button high up
that opens a way below. Quake III's arenas hold no foes of their own;
q3dm7's are knight, wizard, hell_knight. Raised in q3dm7's own palette.

- `RetributionHall`: the start. A portico the run begins on, a hall below
  it under galleries along both walls climbed from the portico, a door at
  the far end that opens as a body comes near, a sanctum beyond under the
  galleries' bridge; ways on from the sanctum and the galleries.
- `RetributionBasin`: a sunken basin, a ledge high over the far end thrown
  up to by a jump pad (or ridden up to by a lift), a button on the ledge
  that draws a bridge over the basin; ways on from the ledge and the
  floor.
- `RetributionCourt`: the hub. A court round a deep pit, balconies high
  along both walls, stairs up to them, a jump pad and (or) a teleporter in
  the pit up to them, a bridge across between them; ways on from the
  floor and both balconies.
- `RetributionDepths`: a well, a stair winding down its walls over itself
  from the way in at the top to the floor, the middle open to drop down, a
  teleporter (or a jump pad) at the foot back up.
- `RetributionShrine`: the key room. The key on a shrine high along the
  far wall, thrown up to by a jump pad or climbed by stairs along two
  walls; a button by the key sinks a floor down from the shrine; taking
  the key opens the closets.
- `RetributionAltar`: the end (or a gate). A door that opens as a body
  comes near, the way out on an altar up a grand stair (or two stairs),
  galleries high on both walls whose guards wake as the player climbs.

## Q3DM7_FOES

A foe for q3dm7's stretches.

## near_door

A door across the cell line x (to x + 1), from y0 to y1, `high` lifts
from lift `z`, that rises when a body comes near it from either side and
shuts again behind (q3dm7's door, its touch round it).

## RetributionHall

The start: a portico, a hall below it under galleries along both walls,
a door at the far end that opens as a body comes near, a sanctum beyond.

## RetributionHall.rise

The portico, a stair down its middle to the hall.

The galleries along both walls, from the portico's stairs up to the
far wall, and their bridge across the sanctum's far end.

The far wall and the door through it, opening as a body comes near;
the galleries run on through it over the sanctum.

## RetributionBasin

A sunken basin, a ledge high over the far end thrown up to by a jump pad
(or a lift), a button on the ledge that draws a bridge over the basin.

## RetributionBasin.rise

The basin, stairs down its long sides.

The ledge high over the far end, the undercroft under it.

The button on the ledge's back wall draws the bridge over the basin.

## RetributionCourt

The hub: a court round a deep pit, balconies high along both walls,
stairs up to them, a jump pad or a teleporter in the pit up to them.

## RetributionCourt.rise

The deep pit in the court's middle, a stair down its -x side.

The balconies along both walls, columns under their edges.

Up to them: a stair to each, a jump pad from the pit, a teleporter
at the pit's foot (by `ups`, two of the three at least).

## RetributionDepths

A well, a stair winding down its walls over itself from the way in at
the top to the floor, the middle open to drop down, a teleporter (or a
jump pad) at the foot back up.

## RetributionDepths.rise

The landing's inner edge open to drop from, down the well.

A jump pad in the well's floor up to the landing, by the wall
behind it.

## RetributionShrine

The key room: the key on a shrine high along the far wall, thrown up to
by a jump pad or climbed by stairs along two walls; a button by the key
sinks a floor down from the shrine.

## RetributionShrine.rise

The shrine along the far wall, the undercroft under it.

Up the -y wall to a landing six lifts up, then along a ledge to
the far wall's corner and up again to the shrine.

The shrine's edge open to drop from.

The button by the key sinks a floor from the shrine to the floor.

## RetributionAltar

The end (or a gate): a door that opens as a body comes near, the way
out on an altar up a grand stair, galleries high on both walls.

## RetributionAltar.rise

The inner wall and its door that opens as a body comes near; the
galleries see over it.

The altar's dais, a grand stair (or two) up to it.

The galleries high on both walls over the floor, from the inner
wall to the dais, open toward the floor.

## Q3DM7_STRETCHES

q3dm7's stretches: [name, role].

## make_q3dm7

One of q3dm7's stretches by its name.
