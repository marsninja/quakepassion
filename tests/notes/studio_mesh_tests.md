# studio_mesh_tests

## crate

A box 64 wide, 32 deep and 16 tall on the origin: eight points, twelve
triangles, facing outward.

## test a mesh knows what it holds, where it is open and what is wrong with it

With its lid off it has four open sides; turned inside out it holds less than nothing.

## test points and triangles are picked by each other, and by the way they face

Looking down, the top is what faces the eye and the bottom what faces away.

## test picked points move, turn, stretch and mirror, and the mesh given is left alone

A quarter turn about the vertical: +x goes to +y.

Mirrored, it still faces outward.

## test triangles are cut in two, three and four, keeping what the mesh holds

Every side cut once: a point for each of the box's eighteen edges.

Only the top cut: the rest is as it was.

## test triangles are pushed out with walls behind them, with or without what was there

The top goes up eight on four walls: it holds eight more of its floor, and is still closed.

With bulkheads the old top stays where it was, inside.

Nothing chosen, or faces that cancel out, push nothing.

## test every primitive is closed, faces outward and fills its box

A ring is as thick as its box is tall: it lies in a flatter one.

One sheet: open all round, facing up.

A cylinder of many sides holds nearly what a round one would; a cone a third of it.

A ring too thin for its own thickness is not made.

## test a mesh written as OBJ text reads back the same, and other programs' files are read

Up is y there: the point at (64, 32, 16) is written as 64 16 -32.

A square face with normals, corners counted back from the end, and a line of nonsense.

One point at two places on the skin becomes two points.

Welded, points in one place are one again, and what nothing uses is gone.

## test a line of sight finds the triangle it meets first and the point it passes nearest

Straight down onto the top, from above its middle.

Behind the eye is not met.

From below, the bottom; and with facing off, still the nearest.

A sight line passing just beside a top corner picks it; one well away from every point picks none.
