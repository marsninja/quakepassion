# cull

Buried faces: what of each brush side the world's other brushes cover.

The live compiler draws every side of every brush whole; where brushes
meet, much of that lies inside another brush or flat against one, never
seen yet drawn, stored and lit. The cutter keeps only the pieces of a side
outside every brush that reaches it, as qbsp does: a piece lying against
another brush's side that faces it is covered, and of two brushes' sides
lying in one plane facing the same way the earlier brush's is kept. Brushes
one can see through (clip, triggers, hints) cover nothing.

## CULL_EPSILON

Pieces cut between a side's pauses.

## split_polygon

The two pieces of a polygon either side of a plane: [front, back], each
empty when nothing lies there. Points on the plane go to both.

## polygon_kept

Whether a polygon has any area worth keeping.

## FaceCutter

Cuts brush sides against the brushes around them.

## FaceCutter.add

Add a brush that covers what lies inside it (its index is the order
added). `outlines` are its sides' windings.

## FaceCutter.near

The brushes whose bounds reach a polygon's (touching counts).

## FaceCutter.outside_of

The pieces of a polygon outside brush `other`, for a side of brush
`owner` lying in the plane (`normal`, `dist`).

In the same plane, facing the same way: the earlier brush's
side is the one kept.

Flat against a side that faces it: covered there.

What is left lies inside the other brush.

## FaceCutter.pieces

The pieces of brush `owner`'s side (its winding `outline`) that no
other brush covers.

## FaceCutter.piece_steps

`pieces` a step at a time, into `found`: it pauses every so many
pieces cut, for a side that many brushes cover.

## material_clear

Whether brushes of a material can be seen through (and so cover
nothing): clip, triggers, hints and the like.
