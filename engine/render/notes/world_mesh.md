# world_mesh

The BSP world as GPU-resident geometry, drawn the way ironwail, vkQuake
and ioq3's opengl2 renderer draw it: at level load every drawable face is
packed once into static vertex buffers (position, texture and lightmap
coordinates, vertex colour, normal and a few per-face parameters), in
chunks of at most 65535 vertices so 16-bit indices address them. Faces are
sorted into surface batches (a pass and a texture), and per frame the CPU
only chooses which faces are visible: their prebuilt 16-bit index runs are
concatenated per chunk and batch, rebuilt only when the visible set changes,
and each batch draws with one call per chunk. Brush models (doors, plats,
trains, rotators) keep their own index buffer and draw with a model matrix.

Shading (lightmaps, light styles, dynamic lights, liquid warp, the Q1 sky,
Q3 shader stages with their tcMods, colour and alpha generators, deforms,
and fog) runs in the shaders below. Every raylib call stays in the render
layer; this module holds the packing (testable without a window), the GLSL
and the index buffers.

---------------------------------------------------------------------------
Shaders. Vertex inputs sit at fixed locations so every program shares the
chunks' vertex arrays.

## WORLD_VERTEX_STRIDE

One packed world vertex (WORLD_VERTEX_FORMAT, spelled out where packed:
native code needs the struct format as a literal), 84 bytes:
0 position (3 floats)       12 texture st (2)      20 lightmap st (2)
28 colour (4 bytes)          32 normal (3 floats)
44 info (4 bytes: flags, autosprite corner, fog + 1, autosprite2 edge)
48 light styles (4 bytes, 255 = none)
52 aux A (4 floats)          68 aux B (4 floats)
Aux A holds the Q1/Q2 light style layer stride and the face's s texture
axis in lightmap samples (a sixteenth of texinfo s), aux B its t axis and
where its lightmap block starts in the atlas (4096 x + y), and info's
autosprite bytes its lightmap's last sample column and row. On a Q3 quad
aux A holds the quad's centre and autosprite radius, aux B the vertex's
own short-edge midpoint and half length for autosprite2, and info's
autosprite bytes its corner number and its sprite_quad code plus 4.

## SURFACE_LIGHTMAP

Per-face flags in info.x.

A single-pass face with light style layers (a studio level's): its
layers are summed by their styles' values, as Q1 and Q2 faces' are.

## PASS_LIT

Surface passes, in draw order within a game. Q1/Q2: lightmapped faces,
the two-layer Q1 sky, opaque liquids, translucent faces. Q3: single-pass
lightmapped faces, additive shaders, layered shaders stage by stage, then
the fog pass over one-sided and two-sided fogged faces.

## WORLD_FOG_LIMIT

Q3 fog volumes the shaders hold at once: as many as the original's
renderer numbers (tr_local.h packs the fog into 5 bits of a surface's sort
key, 0 being none).

## LIGHT_ATLAS_SIZES

Lightmap atlas sizes, smallest first; a map takes the first that holds its
lightmaps. A block's corner is packed into one float as 4096 steps each
way, so past 4096 corners are aligned to `size / 4096` texels.

## AtlasLayout

Where each lightmap block sits in an atlas `size` across: `unit` is the
alignment of the corners (`xs`, `ys`). `fits` is false when the blocks do
not fit the size tried.

## pack_light_blocks

Lay blocks out on shelves in an atlas `size` across, each `layers` copies
of `widths` x `heights` texels side by side with a texel of border round
every copy.

## fit_light_atlas

The smallest atlas of LIGHT_ATLAS_SIZES that holds the blocks; one that
does not fit when none does.

## IndexSpan

A run of indices in one chunk's index buffer.

## SurfaceBatch

A surface batch: one pass over one texture. `sub` separates liquids that
need different warp uniforms (0 still, 1 flowing, 2 unwarped).

## IndexLists

Per chunk, the index bytes of the chosen faces, batch after batch, and
where each batch's indices start: `spans` maps a batch id to its runs.

## batch_key

The batch key of a (pass, texture, sub) triple; keys sort in draw order.

## assign_chunks

Assign faces, in `order`, to chunks of at most `limit` vertices: returns
each face's chunk (-1 for faces not in `order`) and first vertex in it.

## face_triangles

A face's triangles as corner numbers: its own index list (Q3 meshes and
patches), else a fan wound as the renderer has always wound it.

## CURVE_LOD_ERROR

tr_init.c r_lodCurveError: how much error a curve may show, in units at
one unit's distance.

## lod_error_for_volume

tr_surface.c LodErrorForVolume: the error a grid of the LOD group at
`origin`, `radius` across, may show from `eye` looking along `forward`:
r_lodCurveError (`allowance`) over its depth into the view, the nearest
point of the group counted. A negative allowance allows nothing.

## grid_lines

RB_SurfaceGrid's widthTable and heightTable: the columns (or rows) of a
grid drawn when `allowed` error may show: the two borders, and each one
between whose error is no more than that.

## grid_steps

The errors at which a grid's drawn columns and rows change, rising: a
view allowed less than the first draws the fewest, one allowed the last or
more draws them all.

## grid_level

How many of a grid's `steps` a view allowed `allowed` error has passed:
its level of detail, 0 the coarsest.

## grid_index_bytes

A grid `width` vertices wide drawn over `columns` and `rows` alone, two
triangles a cell wound as the whole grid is (formats/q3/bsp.jac emit_grid),
as little-endian 16-bit indices from vertex `base`.

## triangle_points

Triangles over `points` as vertex positions, three floats each, in the
order `corners` names them: a surface drawn from a streamed vertex buffer
rather than the world's chunks.

## SKY_BOX_AXES

gl_warp.c st_to_vec: for each side of the sky box, which of (s, t, 1) each
world axis takes, negative for reversed. The sides are in the order the six
sky images load.

## SKY_BOX_STRIDE

A sky box vertex: its position (three floats) and texture coordinates (two).

## SKY_BOX_REACH

How far each side of the sky box stands from the eye.

## sky_box_vertices

gl_warp.c R_DrawSkyBox and MakeSkyVec: the box's six sides about its
centre, two triangles each: 36 vertices of SKY_BOX_STRIDE bytes, six a side
in the order of the sky images.

## face_index_bytes

A face's triangles as little-endian 16-bit indices from vertex `base`, or
the triangles over `stamp` corners instead (SPRITE_STAMP_CORNERS).

## gather_indices

Concatenate the index runs of `faces` into `lists`, per chunk and batch:
each face adds its runs to every batch in `face_batches[f]` (a face may be
drawn by a pass and fogged by another). Batches keep ascending id order in
each chunk, so a batch's indices are one run per chunk. Returns the spans
added, by batch.

## QUAD_EDGES

tr_shade_calc.c edgeVerts: the six vertex pairs of a quad.

## SPRITE_STAMP_CORNERS

tr_surface.c RB_AddQuadStamp's two triangles (0 1 3, 3 1 2) over a quad's
corners, in this renderer's winding (the file's, reversed).

## SpriteQuad

What tr_shade_calc.c Autosprite2Deform works out for a quad before the
view comes into it. Of the six vertex pairs the two shortest are the quad's
ends: `partners` is each vertex's other end of its edge, and `codes` twice
its edge's rank (0 the shortest) plus which way it goes along the minor axis
(0 forward, 1 back), or -1 for a vertex on neither edge.

## sprite_quad

Autosprite2Deform's edges for the quad `points`, whose two triangles are
`order` (six corner numbers in the file's winding): a vertex goes forward
along the minor axis when its edge does not appear, first vertex then second,
among consecutive indices, and back when it does.

## file_winding

Triangle corners stored in this renderer's winding back in the file's
(each triangle's last two corners swapped).

## pack_world_face

Pack one face's vertices into `out` from byte `offset`. `light_x`,
`light_y` place its lightmap in an `atlas_size` atlas; `layer` is the Q1/Q2
light style layer stride in atlas units and `unit` the atlas's block
alignment (AtlasLayout). With `sprites` (Q3), a quad also
carries what autosprite and autosprite2 need. Q3 vertex colours go through
the overbright shift; their alpha stays raw for alphaGen vertex. Faces
without colours take white at `alpha` (Q2's translucent surfaces).

Autosprite: the quad's centre and radius (tr_shade_calc.c
AutospriteDeform). Autosprite2: each vertex's short edge.

Aux A: the style layer stride and s axis, or the quad's centre and
radius. Aux B: the t axis and lightmap block, or this vertex's
short-edge midpoint and half length (the other midpoint is the
centre's mirror of it).

## ChunkIndices

Index buffers for one set of index lists, one per chunk, grown as needed
and refilled when the lists change.

## ChunkIndices.bind

Bind chunk `c`'s index buffer to the vertex array bound now.

## VisibleIndices

The index lists of one visible face set, kept while the set is reused (the
main view's and a portal view's sets alternate each frame), the batches
with faces in it, by pass (`shown`), and the flare surfaces among it.

## VisibleIndices.curves

The set's Q3 patches that thin with distance, the level of detail each
was last gathered at, and their index lists, rebuilt when a level
changes.

## BrushGroup

A group of brush model faces that share one placement this frame: static
models together (by entity frame, for animated textures), each moving
model alone, and faces lit per frame (`lamp`) one by one. `lead` is a
member face whose placement, frame and light stand for the group; `shown`
lists its batches by pass.

## BrushGroup.was

The lead face's placement as the physics tick in progress began (its
motion as the pose's position), to draw a moving group between ticks.

## BrushGroup.hold

A physics tick begins: keep the lead face's placement.

## BrushGroup.placed

Where to draw the group: its lead face's placement `blend` of the way
through the last physics tick.

## BrushPlacement

A brush group's placement this frame: turned about its pivot, then moved.

## BrushModel

One brush model's faces.

## LIT_VS

Q1/Q2 lightmapped surfaces in one pass (R_BuildLightMap, R_AddDynamicLights,
fullbright texels): each light style layer scaled by its current value
(d_lightstylevalue) and doubled, clamped as the 8-bit lightmap was; palette
fullbrights (texture alpha 0) unlit. Dynamic lights add to the light before
it is doubled at the lightmap's own samples, as R_AddDynamicLights does
(Q1 r_light.c / gl_rsurf.c, Q2 gl_light.c), and the sampled light is then
filtered between samples as the lightmap texture is: a light's radius less
its distance from the face's plane is the most it gives, falling off one
for one with the octagonal distance (the longer of the whole-texel s and t
distances plus half the shorter) from where it meets the plane to the
sample, across the face's texture axes, and nothing once that is below its
minimum light (Q1 dl->minlight, Q2 DLIGHT_CUTOFF). They light either side
of a surface, as in Quake. `lux` is where the pixel lies among the face's
samples (the sample k at k), `axisS`/`axisT` the texture axes in samples
and `lastSample` the face's last sample column and row; `lightBlockUnit`
is the atlas's block alignment (AtlasLayout).

## WARP_VS

Q1/Q2 liquids and translucent faces, unlit (gl_warp.c EmitWaterPolys: 8
texels of sine sway at one radian a second; Q2 SURF_FLOWING scrolls).

## SKY_VS

gl_warp.c EmitSkyPolys: each vertex's direction from the eye onto a
flattened sphere; the back layer scrolls at 8 units a second and the
masked front layer at 16 over it.

## OPEN_SKY_VS

The same two layers on a made level's sky faces, worked out per pixel: its
faces are as large as its rooms, where the original's small ones let a vertex
do (a large face's corners would bend the layers along its diagonals).

## SKY_BOX_VS

The Q2/Q3 sky box: one side's image over its quad (sky_box_vertices), the
box placed on the eye and turned by `model`.

## BACKDROP_VS

What lies behind a Q3 portal surface: the view rendered through it, sampled
where each pixel falls on the screen, or black when `live` is 0.

## BACKDROP_VERTICES

The most vertices of a portal surface streamed in one draw.

## BASE_VS

Q3 single-pass surfaces: texture times lightmap (or vertex light), the
shader's alphaFunc, and dynamic lights per pixel on all but emitters.

## WORLD_WAVE_GLSL

Shared GLSL: Q3 waveforms (tr_shade_calc.c EvalWaveForm, with this
renderer's noise) and fog (RB_CalcFogTexCoords, R_FogFactor).

## SHADER_DEFORM_GLSL

tr_shade_calc.c RB_DeformTessGeometry, shared by the world's stage shader
and the model shader (models.jac), in whichever space the caller's
vertices are in. deformInfo holds each deform's kind (1 wave, 2 move, 3
bulge, 4 autosprite, 5 autosprite2, 6 normal), waveform and spread;
deformWave its wave; deformVector move's push now, or bulge's width,
height and speed (quake.jac packed_deforms).
wave (RB_CalcDeformVertexes): along the normal by the wave, its phase
spread over position unless the wave stands still.
move (RB_CalcMoveVertexes): the whole surface along a vector.
bulge (RB_CalcBulgeVertexes): along the normal by sin(s * width + time *
speed) * height.
autosprite (AutospriteDeform, RB_AddQuadStamp): the quad `quad` (centre,
radius) redrawn square on the view's left and up, facing the viewer,
`corner` choosing which of its corners this vertex is.
autosprite2 (Autosprite2Deform): the quad pivots about its long axis;
`edge` is this vertex's short edge (midpoint, half length) and `code`
its sprite_quad code.
normal (RB_CalcDeformNormals): each normal component pushed by lattice
noise over position and time (tr_noise.c R_NoiseGet4f's interpolation,
over hashed lattice values in place of its rand() table).
viewAxes reads the view's right, up and forward from a view-projection
matrix: its first and last rows, with up on the side the second row says
(a mirror's flipped projection flips left and right alone, as the
original's isMirror does).

## STAGE_VS

Q3 shader stages (tr_shade.c RB_StageIteratorGeneric, tr_shade_calc.c):
deformVertexes, tcGen, the tcMods folded into affine steps split at each
turb, rgbGen/alphaGen, and adjustColorsForFog, all per vertex.

## FOG_VS

tr_shade.c RB_FogPass: the fog colour through the fog image's density.

## wave_code

A Q3 waveform's function as the shaders number it.
