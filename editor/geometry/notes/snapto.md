# snapto

Two things a pointer does that a grid does not: a loop drawn freehand
round what is to be selected, and a move that ends on something already
there (a corner of another brush, a point along one of its edges, a point
on one of its faces) when it comes within reach of it.

## loop_inside

Whether a point of the screen lies inside a loop drawn on it (`loop` is
x, y, x, y ...; the loop closes itself). A point inside an odd number of
its turns is inside.

## loop_thinned

A loop with no more than `most` points: every so many of them kept, the
first and the last among them.

## nearest_on

The point of a stretch of line nearest a point.

## nearest_within

The point of a flat outline's face nearest a point, when the point
stands over the face itself (not past its edges). None otherwise.

## snapped_move

A move made to end on something there. Each corner that is moving is
taken to where `delta` would leave it; if one comes within `reach` of a
corner of what stands still ("corners"), of a point along one of its edges
("edges", which takes corners too) or of a point on one of its faces
("faces", which takes edges and corners too), the move is changed by the
least that puts it there. Otherwise the move is as it was asked.

A nearer goal wins; of two as near, the first found.
