# world_mesh_tests

## spans_are

Whether `spans` are exactly the (chunk, first, count) runs `expected`.

## test world faces fill 16-bit chunks in batch order without splitting a face

Face 1 is not drawn; the others fill chunks of at most 10 vertices.

## test visible faces become one index run per chunk and batch

Face 3 draws in batch 0 and is fogged by batch 2; faces 0 and 1 share batch 1.

Chunk 0 holds batch 0 (face 3), batch 1 (faces 1 then 0), batch 2 (face 3).

A second gather (brush groups) appends after the first.

Batch keys sort by pass, then texture, then liquid kind.

## test world vertices pack position, coordinates, light, styles and sprite data

Uncoloured faces are white at the given opacity.

A face without texture axes (Q3) leaves them out.

A Q1/Q2 face also carries its texture axes in lightmap samples, where
its block starts in the atlas and its last sample column and row, for
R_AddDynamicLights per sample.

Q3 quads also carry their centre, radius and short-edge midpoints. The
indices are q3map's strip (3 0 2, 2 0 1), stored reversed.

Overbright-shifted colour, raw alpha.

Vertex 1 ends the short edge 1-2, midpoint (0, 64, 4), half length 4.

Its edge is the second shortest and it goes forward along the minor axis.

## pivoted

Autosprite2Deform's re-projection of a quad for a view along `forward`,
as world_mesh.jac SHADER_DEFORM_GLSL does it from sprite_quad's codes.

## test autosprite2 pivots a quad about its long axis to face the viewer

A flame 64 tall and 8 wide in the x = 0 plane, q3map's indices.

The short edges are 0-3 and 1-2; the long ones keep their vertices.

The long axis stays where it was and the ends stay 8 wide.

The quad lies square to the view and is not twisted: both ends
run the same way across it.

Its first triangle (file winding 3 0 2) turns clockwise for the
viewer, the side Q3 draws.

A fan's triangles (0 1 2, 0 2 3) list edge 1-2 in order: that end turns
the other way, as the original's index test has it.

## test tcMod steps reproduce the CPU tcMods, turb included

Without turb there is one step, the folded affine map.

## test the lightmap atlas is the smallest size that holds the map's lightmaps

Three 128-texel Q3 pages (130 with their borders) need 512.

A fourth starts the next shelf, two texels under the first.

One page fits the smallest atlas; 226 of them (15 x 15 fit 2048) need 4096.

Q1/Q2 faces lay their light style layers side by side.

Past 4096 a block's corner is aligned so 4096 steps span the atlas.

## test a face with vertex normals packs each vertex's own

A Q3 patch's MakeMeshNormals normals.
