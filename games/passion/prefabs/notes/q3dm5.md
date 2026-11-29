# q3dm5

Prefabs drawn from Quake III's q3dm5, The Forgotten Place: a gothic
place on five levels, its high walks crossing over the halls under them,
its lowest room thrown out of by a jump pad, chasms of fire under its
bridges. Quake III's arenas hold no foes of their own; q3dm5's are
zombie, knight, shambler. Raised in q3dm5's own palette.

- `ForgottenEntry`: the start. A hall, a walk high down its middle over
  the floor, a landing across its far end climbed by a stair up one wall
  (or both) or thrown up to by a jump pad; the walk's near end dropped
  from; ways on from the floor and the walk.
- `ForgottenBridges`: a chasm of lava crossed low by a bridge (whole, or
  broken by a gap to jump, or gone) and high by another from a stair on
  the near ledge to a ledge high on the far side, a jump pad back up.
- `ForgottenHall`: the hub. A floor and a pit half a storey under it, a
  walk high over both from end to end, a stair down into the pit, a jump
  pad in the pit up to the walk, a ledge along the pit's wall; ways on
  from all three levels.
- `ForgottenGallery`: a nave on four levels, a sunken middle, a raised
  dais at the far end, walks high along both walls (or one) climbed from
  the dais and dropped from at the near end.
- `ForgottenVault`: the key room. The key on a platform across a chasm of
  lava, thrown to by a jump pad (and back), over a bridge, or along a walk
  high over the chasm; taking it opens the closets on the platform.
- `ForgottenSanctum`: the end (or a gate). The way out on an island in a
  chasm of lava, reached by a low bridge, a jump pad or from a walk high
  over it; touching the island wakes its guards.

## Q3DM5

The high walks' floor over the floor below.

## q3dm5_foe

A foe for q3dm5's stretches: where `strong`, a shambler only now and then
early in a run, more often as it goes deeper.

## ForgottenEntry

The start: a hall, a walk high down its middle, a landing across its far
end climbed by a stair or thrown up to by a jump pad.

## ForgottenEntry.rise

The walk down the hall's middle and the landing across its far end.

## ForgottenBridges

A chasm of lava crossed low by a bridge (whole, broken or gone) and high
by another from a stair on the near ledge to a ledge high on the far side;
a jump pad back up.

## ForgottenBridges.rise

The low bridge: whole, broken in its middle by a cell's gap, or
gone (the high one the only way over).

The high bridge from a stair on the near ledge to the far high
ledge, a jump pad on the far low ledge back up to it.

## ForgottenHall

The hub: a floor and a pit half a storey under it, a walk high over both
from end to end, a stair down into the pit, a jump pad in it up to the
walk.

## ForgottenHall.rise

The floor, the pit beyond it, the stair down along the -y wall.

The walk from end to end over both, a stair up to its near end.

The jump pad in the pit up to the walk.

The walk's sides open to drop from, over the pit.

The ledge along the pit's +y wall from the floor.

A hole of fire in the pit's far corner.

## ForgottenGallery

A nave on four levels: a sunken middle, a raised dais at the far end,
walks high along both walls (or one) climbed from the dais.

## ForgottenGallery.rise

The near floor, the sunken middle, the dais.

The walks high along the walls, a stair up from the dais to each,
their near ends open to drop from.

## ForgottenVault

The key room: the key on a platform across a chasm of lava, thrown to by
a jump pad, over a bridge, or along a walk high over the chasm.

## ForgottenVault.rise

A jump pad over the chasm to the platform, another back.

A bridge over the chasm, steps up to the platform at its end.

A walk high along the -y wall over the chasm, a stair up to it
on the near floor, a stair down from it to the platform.

## ForgottenSanctum

The end (or a gate): the way out on an island in a chasm of lava,
reached by a low bridge, a jump pad or from a walk high over it.

## ForgottenSanctum.rise

The island, four lifts up, the way out on it.

## Q3DM5_STRETCHES

q3dm5's stretches: [name, role].

## make_q3dm5

One of q3dm5's stretches by its name.
