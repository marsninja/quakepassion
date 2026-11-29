# q3dm3

Prefabs drawn from Quake III's q3dm3, Arena of Death: an arena under the
sky on three levels, a sunken court, the floor round it and walks high
over that, stairs between them everywhere and few railings, so a body
drops from any level to the one below and comes back up another way.
Quake III's arenas hold no foes of their own; q3dm3's are ogre, knight,
demon1. Raised in q3dm3's own palette.

- `DeathGate`: the start. A platform over a sunken court, a stair down
  its middle or two down its sides, a gallery high over the court's far
  end ridden up to by a lift or climbed along a wall; ways on from all
  three levels.
- `DeathTerraces`: three terraces stepping up an arena, two stairs
  between each, their edges open; a ledge high along a wall from the top
  terrace back over the lowest, dropped from at its end.
- `DeathRing`: the hub. A sunken court in a ring of floor, a walk high
  round the walls over the ring, stairs from the court on two to four
  sides and up to the walk at one or two corners, a bridge across the
  court high up; every edge open to drop from.
- `DeathCrossing`: a trench across the arena between two floors, a low
  bridge over it and stairs down into it, a high bridge over all of it
  climbed from either floor.
- `DeathPillar`: the key room. The key on a pillar standing in a moat,
  bridged from galleries along both walls (or one), the galleries climbed
  by stairs (or a stair and a lift); taking it opens the closets.
- `DeathArena`: the end (or a gate). A ledge over a sunken arena, the way
  out on a plinth in its middle, a walk high round its walls; the walk's
  guards wake as the player comes down.

## Q3DM3

The high walks' height over the floor (the floor's ways out under
them open six lifts high, clear of the walks' slabs).

How far over the floor the sky stands, open over all of its levels.

## Q3DM3_FOES

A foe for q3dm3's stretches.

## DeathGate

The start: a platform over a sunken court, stairs down, a gallery high
over the court's far end.

## DeathGate.rise

The platform, its whole front open to drop from.

The gallery high over the court's far end.

## DeathTerraces

Three terraces stepping up an arena, two stairs between each, a ledge
high along a wall from the top terrace back over the lowest.

## DeathTerraces.rise

Two stairs up each terrace's face, the faces open to drop from.

The ledge high along the +y wall from the top terrace back over the
others, its near end open to drop from.

## DeathRing

The hub: a sunken court in a ring of floor, a walk high round the walls
over the ring, stairs from the court and up to the walk, a bridge across
the court high up; every edge open.

## DeathRing.rise

The ring of floor, the court sunk inside it.

The walk high round the walls.

Up to the walk: along the -y side, the +y side, or both.

Every edge open: the court's rim and the walk's.

What lies in the court wakes as the player comes into it; a guard
walks the ring under the walk.

## DeathCrossing

A trench across an arena between two floors, a low bridge over it and
stairs down into it, a high bridge over all of it climbed from either
floor.

## DeathCrossing.rise

The floors either side of the trench, deep enough to walk under
the low bridge.

Stairs down into the trench from both floors.

The high bridge, four cells wide, from over the near floor to the
far wall, climbed from the near floor (and the far one).

The trench's foes wake as the player sets foot on a bridge.

## DeathPillar

The key room: the key on a pillar standing in a moat, bridged from
galleries along both walls (or one), the galleries climbed by stairs (or a
stair and a lift).

## DeathPillar.rise

The floor, the moat sunk round the pillar, steps up out of it.

The galleries along both walls, climbed from the near end.

The bridges from the galleries to the pillar's top.

## DeathArena

The end (or a gate): a ledge over a sunken arena, the way out on a
plinth in its middle, a walk high round its walls.

## DeathArena.rise

The walk high round the arena's three far walls, a stair up to it
from the arena's floor.

The plinth in the arena's middle, steps up its four sides, the way
out on it.

## Q3DM3_STRETCHES

q3dm3's stretches: [name, role].

## make_q3dm3

One of q3dm3's stretches by its name.
