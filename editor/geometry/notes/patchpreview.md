# patchpreview

A patch as the games would make it: the triangles the renderer's curve
code tessellates it into (tr_curve.c), and the lattice its collision is
traced against (cm_patch.c), both worked out by the engine's own code from
the patch's control points, to be drawn over the studio's prisms.

## lattice_edges

The edges of a grid of points (rows of points), each to the next along
its row and to the one below it.

## patch_takes

Whether control points make a grid the games' code takes: odd sizes of
three or more, and a point for every place.

## render_rows

The rows of points the renderer draws a patch with, at a subdivision
(the games' r_subdivisions; smaller is finer). Nothing for a grid the
games' code does not take.

## collide_rows

The rows of points a patch's collision is traced against: the control
grid subdivided until it lies on the curve, as cm_patch.c does before it
makes its facets. Nothing for a grid the games' code does not take.
