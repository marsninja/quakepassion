# adjoin

Faces that meet: whether two flat outlines in one plane share a length
of edge or lie over one another, and which faces of a brush share an edge
with one of them. A pick spreads by these: over a floor made of many
brushes without leaping to a floor across the room, or from a face to the
faces round it.

## shared_run

How long two edges run along each other, when they lie on one line.

Both ends of the other edge on this edge's line.

## inside_outline

Whether a point lies inside a flat outline (a convex one, its corners in
order), in the outline's own plane and not on its edge.

## outlines_adjoin

Whether two outlines that lie in one plane adjoin: they share more than
a point of edge, or one lies over part of the other. Two that only touch
at a corner do not.

No edge in common: one over part of the other still counts. A corner of one inside the
other, or its middle (when the two are the same shape), or two edges that cross.

## faces_beside

The faces of a brush that share an edge with one of its faces: their
places among the brush's outlines. A side that makes no face has none.

## sides_used

The sides of a brush that make a face, given its outlines: the places of
those with three corners or more.
