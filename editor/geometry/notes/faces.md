# faces

Brushes changed and made by their faces: a side dropped or turned to face
the other way, and brushes that stand on a face: a cone, a prism the face
pushed out, walls round its edge.

## brush_bounded

Whether a brush closes on every side: none of its faces runs out to the
edge of the world.

## sides_dropped

A brush without some of its sides: the others reach on to close it. No
sides when they do not close without them.

## side_flipped

A brush with one side facing the other way: what lay beyond that face,
as far as the other sides close it. No sides when they do not.

## outline_width

How wide a face is at its narrowest: the least, over its edges, of how
far the face reaches from that edge's line.

## cone_on

A cone standing on a face: its outline for a base, its point `height`
out from the middle. No sides when the face has no outline.

## prism_on

A face pushed out into a brush of its own, `depth` deep.

## walls_on

Walls round a face's edge: one brush an edge, `depth` out from the face
and `thickness` in from the edge.

Into the face from this edge.
