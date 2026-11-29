# studio_snapto_tests

## test a point is inside a loop drawn round it, whatever the loop's shape

An L: the notch is outside.

Drawn the other way round it is the same loop.

## test a move ends on a corner, an edge or a face that it comes within reach of

A box 64 on a side stands with a corner on the origin; a point is moved toward it.

Seven and three short of the corner: within reach, and so on to it.

Out of reach it is the move as asked; and with no snapping at all.

Part way along an edge: to corners it is out of reach, to edges it lands on the edge beside it.

Over the middle of the face: only faces takes it, straight on to the face.

Past the face's edge the face is not there to land on, but its edge still is.

Nothing to land on, nothing moving: the move as asked.
