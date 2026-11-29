# extrude

Sweeps: a flat outline carried along a line or a path of points, leaving a
brush for each convex piece of the outline along each stretch of the path.
Where the path turns, the stretches are cut on the plane that halves the
turn, so that they meet without a gap and without one running into the next.

## PROFILE_KINDS

The outlines there are names for.

## profile_pieces

An outline by name: its convex pieces, each the corners of the piece as
(across, up) within a square from -0.5 to 0.5. `count` is how many sides a
round one has.

## profile_of

An outline taken from a brush: its corners as seen along the y axis
(across is x, up is z), about the middle of its box, as one piece of the
size it is. Answers the piece and how wide and tall it is.

## distinct

The path with the points that repeat the one before them left out.

## sweep_frame

Across and up for a stretch running `along`: square to it, up being the
world's unless the stretch runs straight up or down.

## meets

Where the line through `start` along `along` meets the plane through
`spot` whose normal is `normal`.

## joint

The plane a stretch is cut on where it meets another: square to the way
that halves the turn between them.

## sweep_brushes

Sweep an outline's pieces along a path. `wide` and `tall` are the size of
the outline's square; `closed` joins the path's end to its beginning. A
brush for each piece along each stretch, every side in `material`.

Cut square at the path's own ends, on the halving plane at a turn.
