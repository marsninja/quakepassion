# q3dm4

Prefabs drawn from Quake III's q3dm4, The Place of Many Deaths: a great
floor sunk deep under its ledges, pits of lava in it, a tower standing out
of a lava moat in its middle reached by a causeway or a teleporter, and a
long climb winding up over a lake of lava. Quake III's arenas hold
no foes of their own; q3dm4's are zombie, ogre, hell_knight. Raised in
q3dm4's own palette.

- `ManyGate`: the start. A ledge over a floor half a storey down, a broad
  stair, two narrow ones or a lift down, pits of lava in the floor; ways on
  from the floor and the ledge.
- `ManyDeathsPit`: a ledge in over a deep pit, a stair down its wall,
  channels of lava across its floor to jump, a teleporter (or a lift) back
  up to the ledge; ways on from the floor beyond the lava.
- `ManyTower`: the hub. A tower in a moat of lava in a hall's middle, a
  causeway to its top from a ledge high along the far wall (climbed by a
  stair) and a teleporter at the moat's edge (or teleporters both ways);
  ways on from the floor and the ledge.
- `ManyClimb`: the climb out of the fire. A lake of lava under the sky, three
  causeways over it side by side, a flight in each, turning back on itself
  at landings over the lake from the shore to the high far end; the whole
  climb in sight across the lake, a jump pad now and then from the shore to
  the turn half way up, its edge dropped from back to the shore.
- `ManyForge`: the key room. A lake of lava between the shore and the
  key's platform, crossed by stepping stones (a gallery over them too), a
  bridge drawn out when a button high on the far wall is shot, or a pair
  of teleporters.
- `ManyAltar`: the end (or a gate). A moat of lava before the dais the way
  out stands on, crossed by a bridge drawn out by a button, by a
  teleporter or by stepping stones; its guards wake as the player
  crosses.

## Q3DM4_FOES

A foe for q3dm4's stretches.

## ManyGate

The start: a ledge over a floor half a storey down, stairs or a lift
down, pits of lava in the floor.

## ManyGate.rise

The ledge's front, open to drop from but by the stairs.

A walk on along the +y wall over the floor, to the far wall.

Pits of lava in the floor, clear of the stairs' feet and the ways
out.

## ManyDeathsPit

A ledge in over a deep pit, a stair down its wall, channels of lava
across its floor, a teleporter or a lift back up to the ledge.

## ManyDeathsPit.rise

A walk along the +y wall over the pit from the ledge to the far
wall, open to drop from along its middle.

Channels of lava across the floor, a cell wide, to jump.

## ManyTower

The hub: a tower in a moat of lava, a causeway to its top from a ledge
high on the far wall, a teleporter at the moat's edge.

## ManyTower.rise

The moat round the tower, in four reaches, and the tower.

The ledge high along the far wall, over the floor, a stair up the
+y wall to it.

The causeway from the ledge to the tower's top, and the teleporter
at the moat's edge up to it (or both ways).

The tower's guard wakes as the player reaches its top.

## ManyClimb

The climb out of the fire: a lake of lava under the sky, three causeways
over it side by side, a flight in each, turning back on itself at landings
from the shore up to the high far end; a jump pad now and then from the shore
to the turn half way up.

## ManyClimb.rise

The shore, and the lake from it to the far wall.

The first causeway along the -y wall, up to the far landing.

A pier under the far landing, standing in the lake.

The second down the middle, back over the lake to the near landing
over the shore.

The third along the +y wall, up to the high far end.

The near landing's edge to drop from, to the shore; a jump pad on
the shore up to it.

What holds the top wakes as the player turns onto the last flight.

## ManyForge

The key room: a lake of lava between the shore and the key's platform,
crossed by stepping stones, a bridge a shot button draws out, or
teleporters.

## ManyForge.rise

The lake between the shore (x < 7) and the key's platform.

Stepping stones a cell of lava apart.

A bridge drawn out across the lake when the button high on the
far wall is shot.

The key on a dais at the platform's far end.

## ManyAltar

The end (or a gate): a moat of lava before the dais the way out stands
on, crossed by a drawn bridge, a teleporter or stepping stones.

## ManyAltar.rise

The dais, two steps, the way out on it; ledges either side.

## Q3DM4_STRETCHES

q3dm4's stretches: [name, role].

## make_q3dm4

One of q3dm4's stretches by its name.
