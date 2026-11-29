# patch_collide

Quake III curved-surface collision geometry (cm_patch.c).

A patch's control grid is subdivided for collision on its own terms, never
from the rendered tessellation (CM_GeneratePatchCollide): columns and rows are
split until every approximating point is within SUBDIVIDE_DISTANCE of the true
curve, identical columns are dropped, and each grid cell becomes one facet
(a flat quad) or two (triangles). A facet is its surface plane plus border
planes around its edges, axial and edge bevels (CM_AddFacetBevels) and the
flipped surface plane that closes its back. CollisionMap.add_patch turns the
facets into hull cells and the sweep in collision.jac traces them
(CM_TraceThroughPatchCollide).

Pure geometry, like the vector math: no graph here on purpose.

## PatchPlane

A patch plane (patchPlane_t): the points p with normal.p == dist.

## PatchFacet

One facet (facet_t): `surface` and each of `borders` index the patch's
plane list. A border faces away from the facet unless `inward`, in which case
the facet uses it flipped. `mins`/`maxs` bound the facet's winding (the axial
bevels), or are empty when it had none.

## PatchFacet.outward

The facet's planes as (normal, dist) facing out of it: the surface plane
first, then each border, flipped where inward. The last is the flipped
surface plane closing the back (CM_AddFacetBevels' opposite plane).

## PatchGrid

cGrid_t: points[column][row] exactly on the curve once subdivided.

## PatchGrid.set_wrap_width

CM_SetGridWrapWidth: the left and right columns meet (a closed tube).

## PatchGrid.subdivide_columns

CM_SubdivideGridColumns: collapse each approximating column that lies
within SUBDIVIDE_DISTANCE of its linear midpoints, else split its curve
segment in two, until all of them are close enough.

Columns i and i + 2 interpolate the curve; i + 1 approximates it.

CM_Subdivide: a, out1, out2, out3, c

The new approximating column i + 1 may collapse or split again.

## PatchGrid.remove_degenerate_columns

CM_RemoveDegenerateColumns: drop a column equal to the next one.

## PatchGrid.transpose

CM_TransposeGrid: swap rows and columns (and their wrap flags).

## patch_needs_subdivision

CM_NeedsSubdivision: the quadratic curve a, b, c bows at least
SUBDIVIDE_DISTANCE (16) from its chord's midpoint.

## patch_points_match

CM_ComparePoints: equal within POINT_EPSILON on every axis.

## patch_plane_match

CM_PlaneEqual: 1 if `plane` matches `normal`/`dist`, -1 if it matches them
flipped, 0 otherwise (NORMAL_EPSILON 0.0001, DIST_EPSILON 0.02).

## side_of

A point's side of a plane beyond `epsilon`: 1 front, -1 back, 0 on.

## base_winding

BaseWindingForPlane: a MAX_MAP_BOUNDS square on the plane.

## chop_winding

ChopWindingInPlace: the part of `points` in front of the plane, within
`epsilon`; empty when nothing is.

Avoid round-off on axial planes, as the original does.

## facet_winding

The winding of `facet`'s surface plane cut by its borders (flipped to keep
the facet side), skipping borders equal to the surface plane when `skip_own`
(CM_AddFacetBevels) and failing on an unresolved border (CM_ValidateFacet).
Empty when nothing is left.

## PatchCollide

patchCollide_t with the plane and facet builders of cm_patch.c.

## PatchCollide.find_plane

CM_FindPlane: the plane through a, b, c (normal out of their clockwise
order), reusing a same-facing plane all three lie on within
PLANE_TRI_EPSILON; -1 for a degenerate triangle.

CM_PlaneFromPoints

## PatchCollide.find_plane2

CM_FindPlane2: an equal plane either way round, else a new one, and
whether the one found is flipped.

## PatchCollide.grid_plane

CM_GridPlane: a cell triangle's plane, else its partner's.

## PatchCollide.edge_plane

CM_EdgePlaneNum: the plane standing on cell edge `k` (0 top, 1 right,
2 bottom, 3 left, 4/5 the diagonal out of triangle 0/1), perpendicular to
the surface beside it.

"should never happen": the original then reads past its planes.

## PatchCollide.set_border_inward

CM_SetBorderInward: which way each border faces from the facet's
corners (`which` -1 the whole cell, 0/1 its triangles); a border the
corners lie on is dropped (-1), which fails the facet.

CM_PointOnPlaneSide: a missing plane counts as on it.

A flat side border.

A bisecting border.

## PatchCollide.validate_facet

CM_ValidateFacet: the borders bound a winding of sane size.

## PatchCollide.add_bevel

Add bevel `plane` to the facet's borders unless it is the surface
plane or already a border (either way round). A `slanted` edge bevel must also
keep part of the facet's `winding` behind it.

An edge bevel must leave some of the facet behind it.

## PatchCollide.add_facet_bevels

CM_AddFacetBevels: axial planes bounding the facet's winding, the
slanted axial planes along its non-axial edges, then the flipped surface
plane closing its back.

A degenerate edge.

Only non-axial edges.

A proper edge bevel has the whole winding behind it.

The opposite plane.

## PatchCollide.keep_facet

Keep a facet the borders close (CM_ValidateFacet), with its bevels.

## PatchCollide.from_grid

CM_PatchCollideFromGrid: a plane per cell triangle (shared where
coplanar), then per cell one quad facet or two triangle facets whose
borders are the neighbouring cells' planes, or planes standing on the
edge where there is no neighbour or it is coplanar (noAdjust).

A missing or coplanar (noAdjust) neighbour takes a plane
standing on the edge instead.

Degenerate.

Two separate triangles.

## winding_bounds

WindingBounds: [mins, maxs] of a winding.

## snap_patch_vector

CM_SnapVector: a direction within NORMAL_EPSILON of an axis becomes it.

## generate_patch_collide

CM_GeneratePatchCollide: facets for a `width` x `height` quadratic patch
whose control `points` are packed as concatenated rows.

The grid points now lie exactly on the curve; the approximate surface
through them is what traces collide with.

Expanded by one unit for epsilon purposes.
