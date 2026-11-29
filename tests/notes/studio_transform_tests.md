# studio_transform_tests

## room

A floor, a cube from the origin to (64, 64, 64), and a player start.

## test a turn about a given pivot swings the selection round it

A quarter turn about the vertical through the origin: +x goes to +y.

About the x axis through (0, 0, 32) the cube tips over onto its side.

Thirty degrees leaves a brush of the same size, off the axes.

## test a stretch about a given pivot leaves the pivot where it is

About its far corner it grows the other way.

## test with the lock off a material stays where it lies while its face moves

Locked, the mappings take up the move.

Stretched with the lock off, a texel is as big as it was.

## test inflating pushes every side out, and leaves alone a brush it would empty

Sixteen in from every side would leave nothing of a brush thirty-two across.

## test a group keeps a pivot of its own, which moves and turns with it

A lone brush has nowhere to keep one.

Turned about the origin, the pivot swings round with the brushes.

## test a patch's control points turn and stretch with its brushes

A quarter turn about the vertical through the origin: (x, y) to (-y, x).

## floor_of

The lowest any of an entity's brushes reaches.

## test a mirrored patch built again thickens toward the side it did

Each row runs the other way now, so the sheet faces the way it did.

Bent a little, it is built again from its points: as thick, the same way.

## test a patch takes another curve, another thickness and another fineness, undoably

One curve cannot shrink, and a way that is neither is refused.

Thicker: the sheet lies at 64 and reaches twenty-four under it.

Finer: more prisms from the same points.
