# curve_tests

Q3 patch meshes for drawing: subdivision by error, stitching, the errors
rows and columns are dropped by, and vertex normals.

## quarter_pipe

A 3 x 3 patch bent a quarter turn about z, `radius` out, 64 tall.

## test a flat patch is two triangles and a curved one is split until it is within r_subdivisions

Every inner row and column runs straight: only the corners are left.

The quarter pipe's midpoint is 22.6 units off its chord, and each half
5 off its own: two rounds of splitting, nine columns. Its straight rows
collapse to the two ends.

Texture coordinates run with the vertices.

Every piece now lies within r_subdivisions of the curve, and the
vertices turn steadily round the bend.

A gentler bend, or a looser r_subdivisions, needs fewer columns.

Wound as before: the first triangle's side faces out of the bend.

## plain_grid

A grid of plain vertices at `points`, `width` across.

## test a patch gets its finer neighbour's vertex on the edge they share

`fine` has a vertex in the middle of its first row, bowed 3 units out;
`coarse` runs straight between the same two ends along its last row.

R_GridInsertColumn: a column between the two, the shared row's vertex
where the neighbour's is and the other row's half way.

Now the edges match: nothing more to stitch, either way.

A neighbour along a column gets a row instead.

## test a grid keeps the error each column was added for and thins by it

R_SubdividePatchToGrid's table: the ends and the middle of the bend
always draw; the quarter points were added for the 5.06 units a half
bend's control points lay off their chord, the eighth points for the
1.13 (outer) and 1.37 (inner) a quarter's did. An error is kept as one
over its length.

RB_SurfaceGrid: a column is drawn while its error is within what the
view allows.

The errors at which what is drawn changes, rising (the two sides of
the bend may differ in their last bits), and the level a view is at.

A flat patch has nothing to drop.

The coarsest pipe is two cells, wound as the whole grid is.

## test LodErrorForVolume allows less error the deeper a group lies in the view

1000 units ahead, 100 across: its nearest point is 900 deep.

Depth is along the view's axis, either way; off to the side counts for nothing.

Inside the group, or within a unit of it, the whole allowance.

r_lodCurveError scales it, and below zero allows nothing.

A column is drawn out to 250 times the error it was added for: the
quarter pipe's eighth points (1.13 and 1.37 units) to 283 and 343 units,
its quarter points (5.06) to 1265.

## test MakeMeshNormals gives each vertex the normal of the grid round it

Round the quarter pipe the normals turn with the bend, level throughout.

A tube whose first and last columns coincide: the seam's normal takes
the faces on both sides of it, as every other corner's does.

The same strip open at the seam: its end vertex sees one face only.

## neighbours

A finer and a coarser grid sharing an edge.

## test a stitched vertex drops with its neighbour's, and shared vertices share an error

R_GridInsertColumn: the new column carries the error of the vertex it
was added to meet, and the grid's normals are made again.

R_FixSharedVertexLodError: a later grid of the group takes the first
one's error for an inner border vertex they share.

Another LOD group keeps its own.
