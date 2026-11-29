# q3dm1

Prefabs drawn from Quake III's q3dm1, Arena Gate: a small gothic arena
on two floors, its halls and courts high and its lower court and crypt
sunk under them, a great arched gate between, its courts open to a sky far
overhead. Quake III's arenas hold no foes of their own; q3dm1's are knight, hell_knight, ogre. Raised in
q3dm1's own palette.

- `GateCourt`: the start. A terrace the run begins on, stairs down (in
  the middle or along a wall) to a court cut across by the great gate's
  arch, a far terrace beyond thrown up to by a jump pad or reached along a
  ledge high on the wall through the gate's pier; ways on from both
  terraces and the court beyond the gate.
- `GatePit`: a hall, a pit across its middle crossed by a bridge, by a
  walk along one wall, or not at all (a stair down and jump pads up);
  what waits in the pit wakes as the player crosses.
- `GateNave`: the hub. A nave between arcades, galleries over both aisles
  joined by a bridge across the nave's far end, climbed by stairs in the
  aisles, a jump pad or a lift; an apse sunk at the far end; ways on from
  the apse and both galleries.
- `GateCloister`: a court open to the sky, a walk round it under an upper
  walk, a stair up through the upper walk at one side; ways on from both
  walks.
- `GateCrypt`: the key room. A crypt sunk under the floor, the key on a
  ledge across it over a bridge, on a plinth on its floor, or on the ledge
  thrown up to by a jump pad; taking it opens the closets in the crypt.
- `GateDais`: the end (or a gate). A dais under an arch, galleries along
  both walls to it, climbed by a grand stair, stairs at the galleries'
  feet or a jump pad; its guards wake as the player comes up.

## Q3DM1_FOES

A foe for q3dm1's stretches.

## GateCourt

The start: a terrace, stairs down to a court cut by the great gate's
arch, a far terrace beyond reached by a jump pad or along a high ledge.

## GateCourt.rise

The terraces at either end.

Down from the near terrace: a broad stair in the middle, or a
narrow one along the -y wall.

The great gate: a wall across the court, free-standing under the
sky, a high arch through it.

A ledge high along the +y wall from terrace to terrace, through a
door in the gate's pier; else a jump pad up to the far terrace.

The far terrace's edge to drop from, back into the court.

What holds the far terrace wakes as the player comes through the
arch.

## GatePit

A hall, a pit across its middle, crossed by a bridge, a walk along a
wall, or by a stair down and jump pads up the far side.

## GatePit.rise

No way across but down: a stair into the pit from the near side.

Jump pads in the pit's floor throwing a body up to either side.

What waits in the pit wakes as the player crosses (or goes down).

## GateNave

The hub: a nave between arcades, galleries over both aisles joined by a
bridge across its far end, an apse sunk beyond.

## GateNave.rise

The apse, sunk at the far end, its steps down across the nave (or
in its middle).

The arcades between nave and aisles.

The galleries over the aisles, from past the aisle stairs' tops.

The bridge across the nave's far end between the galleries.

Edges of the galleries to drop from, into the nave.

The galleries' guards wake as the player reaches the nave's
middle; a guard walks the -y aisle.

## GateCloister

A court open to the sky, a walk round it under an upper walk, a stair
up through the upper walk at one side.

## GateCloister.rise

The stair up through the upper walk, and the hole it comes up by.

The upper walk round the court.

Columns along the court's edge holding the upper walk up.

Plinths in the court's corners.

The upper walk's inner edge to drop from, into the court.

## GateCrypt

The key room: a crypt sunk under the floor, the key across it on a
ledge over a bridge, on a plinth on its floor, or on the ledge thrown up
to by a jump pad.

## GateCrypt.rise

The key on a plinth on the crypt's floor, a broad stair down.

The far ledge, at the floor's height, the key on it; a stair up
out of the crypt along the -y wall.

The ledge's edge to drop from, back into the crypt.

## GateDais

The end (or a gate): a dais under an arch, galleries along both walls to
it, climbed by a grand stair, stairs at the galleries' feet or a jump pad.

## GateDais.rise

The galleries' inner edges to drop from.

The arch on the dais, the way out under it.

The dais's guards wake as the player comes up to it.

## Q3DM1_STRETCHES

q3dm1's stretches: [name, role].

## make_q3dm1

One of q3dm1's stretches by its name.
