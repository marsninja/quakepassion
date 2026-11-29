# studio_touchup_tests

A terrain four cells by three: flat at 0 but for a terrace at 32 over its
two eastern columns of corners, and one corner of that up at 40.

## test corners go together when they are joined along the grid within a variance of height

The low ground: three columns of four corners.

The terrace without its raised corner, and with it once the variance takes it in.

With variance enough for the step, the whole terrain.

Nothing goes below the base.

## test cells go together by the mean height of their corners, and have corners and a border

The two western columns of cells lie flat; the third climbs the step.

Their corners: three columns of four.

The edge of two columns of three cells: 2 + 2 across the ends, 3 + 3 up the sides.

Along the terrain's own surface, just above it.

One cell on the terrace has four sides, the raised corner's among them.

## ground

A scene with the terraced terrain standing on the origin, and its item.

## land_of

The terrain of that scene, and how high and low its brushes reach.

## spans

Whether a terrain's brushes reach from one height to another.

## test a corner of a terrain is moved with the corners that go with it

On the terrace, with no variance: its seven corners at one height, not the raised one.

They are all at 40 now: touched again, the eighth goes with them.

With variance for the step, a touch on the low ground takes the terrace too.

## test cells of a terrain are lifted, and its top and its bottom moved apart

The top: every height up by sixteen, the underside where it was.

The bottom: sixteen lower, the base that much thicker, the top where it was.

And sculpting still works on it where it now stands.

A bottom moved up through its own base, or a part that is neither, is refused.
