# studio_meshcut_tests

## crate

A box 64 by 32 by 16 with a corner on the origin.

## test triangles are cut along a plane, with one new point where two of them share a side

The plane crosses the four long sides and the four faces' diagonals: eight new points, all on it.

The two end faces are left; each of the eight triangles it passes through becomes three.

Their places on the skin lie between those of the ends of the sides they cut.

A plane that misses, or only touches a face, cuts nothing; nor does a plane with no way across.

Only the chosen triangles are cut: the rest keep their corners.

## test a plane through a corner cuts a triangle in two

Both halves face the way the whole did.

Off the corner it is three.

## test a cut falls on every pose alike, measured at the frame in hand, and is undone whole

The second frame twice as long: the cut is measured there, a third of the way along.

A plane that passes through nothing changes nothing.

## test a tag is turned where it stands, at one frame or at all

About the upright: what pointed along x points along y; the upright itself stays.

At every frame, about x: the upright tips toward... y goes to z.

Each axis is still a unit long and they still stand square to one another.
