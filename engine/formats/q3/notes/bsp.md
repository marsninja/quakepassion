# bsp

Quake III BSP46 surfaces, quadratic patches, and cluster visibility.

## lightmap_coordinate

A vertex's lightmap coordinate. q3map leaves the coordinates of surfaces
it gave no lightmap (vertex-lit terrain) unset, and some are not numbers:
they are never sampled, so they read as 0.

## add_vertex

Shared renderer addresses texel centers; Q3 UVs already address the whole tile.

## patch_grid

A patch face's grid (tr_curve.c R_SubdividePatchToGrid at `subdivisions`,
r_subdivisions). The control grid itself is kept on the face for collision
(cm_patch.c).

## emit_grid

Give a face its grid's vertices and their normals, row by row, two
triangles a cell, and what the renderer needs to thin the grid with distance.

## tessellate

Tessellate one patch on its own (no neighbours to stitch to).

## parse_q3

Read a Q3 BSP. `subdivisions` is r_subdivisions, the error its patches are
subdivided to.

dfog_t: shader name, brush and visible side. Fog brushes are axial, their
first six sides bounding -x, +x, -y, +y, -z, +z.

Patch faces and their grids, emitted once neighbours are stitched.

SURF_SKY (4) faces show the sky behind them; SURF_NODRAW (128)
nothing; flares (kind 4) have no geometry of their own.

dsurface_t lightmapOrigin, lightmapVecs[0] and lightmapVecs[2].

tr_bsp.c ParseMesh: the LOD group's bounds, in lightmapVecs.

R_LoadSurfaces takes fogNum unchecked; some shipped maps (q3tourney6)
carry indices past their fog list, which means no fog.

R_StitchAllPatches and R_FixSharedVertexLodError, then the grids
become the faces' vertices.

dleaf_t area: -1 in solid.
