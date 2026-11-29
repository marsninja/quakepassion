# curve

Quake III patch meshes for drawing (tr_curve.c, and tr_bsp.c's stitching).

A patch is a grid of quadratic control points. R_SubdividePatchToGrid turns
it into the grid of vertices it is drawn with: a control column is split
while the curve's midpoint lies further than r_subdivisions from the chord
of its neighbours, the approximating points are put on the curve, and rows
and columns that run straight are dropped. R_StitchAllPatches then gives
neighbouring patches of one LOD group the same vertices along the edges they
share, so no crack shows between a finely and a coarsely subdivided one.

Every row and column keeps the error it was added for (widthLodError,
heightLodError): the renderer leaves out those a distant view does not need
(tr_surface.c RB_SurfaceGrid; engine/render/world_mesh.jac). MakeMeshNormals
gives each vertex its normal from the grid around it, and
R_FixSharedVertexLodError makes vertices that neighbours share drop together.

Collision keeps its own facets from the control points
(physics/patch_collide.jac, cm_patch.c).

## CURVE_GRID_LIMIT

tr_local.h MAX_GRID_SIZE: the most rows or columns a grid mesh holds.

## CURVE_SUBDIVISIONS

tr_init.c r_subdivisions: how far, in units, a curve may lie from the
straight line drawn in its place.

## CURVE_COLINEAR

What R_SubdividePatchToGrid writes in its error table for a column whose
points all lie on the line of their neighbours.

## Vertex

A drawVert_t: position, normal, texture and lightmap coordinates, colour.

## lerp_vertex

tr_curve.c LerpDrawVert: the vertex half way between two (colours as the
original's bytes, halved by a shift).

## CurveGrid

A patch's vertices row by row (srfGridMesh_t) and the LOD group q3map put
it in: patches with the same origin and radius must subdivide alike.
`width_errors` and `height_errors` hold, for each column and row, the error
it was added for (widthLodError, heightLodError; 0 for one always drawn):
it is drawn while that is no more than the view's allowance.

## CurveGrid.reshaped

Vertices were added since the normals were last made.

## CurveGrid.border

One of the grid's four borders, in order: 0 the first row, 1 the last,
2 the first column, 3 the last.

## CurveGrid.insert_column

tr_curve.c R_GridInsertColumn: a column before `column`, half way
between its neighbours, with `point` in row `row`, drawn while `error`
is allowed. The normals are made again once the stitching is done
(stitch_all_patches); the original makes them after every insert, to
the same end.

## CurveGrid.insert_row

tr_curve.c R_GridInsertRow: a row before `row`, half way between its
neighbours, with `point` in column `column`, drawn while `error` is
allowed.

## CURVE_NEIGHBORS

tr_curve.c MakeMeshNormals' neighbors: the eight grid directions round a
vertex, in turn.

## grid_wraps

Whether a grid's first and last columns coincide (MakeMeshNormals'
wrapWidth: a tube), or with `rows` its first and last rows (wrapHeight).

## make_mesh_normals

tr_curve.c MakeMeshNormals: each vertex's normal, the sum of the normals
of the up to eight triangles it makes with its neighbours round it. A
neighbour that coincides with the vertex is looked for up to three steps
out, and round the seam of a grid that wraps.

The edge of the patch.

A degenerate edge: look further out.

## transposed

Rows and columns swapped (tr_curve.c Transpose).

## curve_error

How far the curve through three control points lies from their chord at
its middle (R_SubdividePatchToGrid's dist-from-line).

## subdivide_patch

tr_curve.c R_SubdividePatchToGrid: the grid a `width` x `height` patch of
control `points` draws with. `subdivisions` is r_subdivisions.

Check the subdivided midpoints against the control points.

Every point is on the line: the column goes later.

Insert two columns and replace the peak, then check this set
again: it may need more.

PutPointsOnCurve: the approximating points onto the curve.

Cull the rows and columns that are colinear.

The original also transposes a grid taller than wide for longer
triangle strips, which shows no difference and is left out.

## points_meet

Whether two points are within `slack` on every axis.

## merged_points

tr_bsp.c R_MergedWidthPoints and R_MergedHeightPoints: whether two of a
border's inner points coincide.

## stitch_patches

tr_bsp.c R_StitchPatches: where `first` has a vertex between two that are
neighbours on a border of `second`, give `second` that vertex too (one
column or row a call), drawn as long as `first`'s is. True when it did.

The vertex between them and its error. (Walking backwards
the original reads the table at k + 1, past its end for the
first pair; the vertex's own entry is what it means.)

A crack at the highest detail: close it.

## stitch_all_patches

tr_bsp.c R_StitchAllPatches: stitch every grid against the grids of its
LOD group (itself included) until none changes, then make the normals of
the grids that gained vertices. Returns the stitches made.

## same_lod_group

Whether two grids are in one LOD group: the same origin and radius.

## fix_shared_lod_errors

tr_bsp.c R_FixSharedVertexLodError_r: every later grid of `first`'s LOD
group takes `first`'s errors for the inner border vertices they share, so
both drop them at the same distance; a grid that took any passes its own on
in turn. Borders with merged points are never synced.

## fix_all_shared_lod_errors

tr_bsp.c R_FixSharedVertexLodError: sync the LOD errors of every group's
shared border vertices, once the groups are stitched at full detail.
