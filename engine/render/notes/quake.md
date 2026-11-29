# quake

The BSP world renderer: textures, lightmaps and shader stages uploaded at
level load, and every frame the visible surfaces drawn from GPU-resident
vertex chunks by the shaders in world_mesh.jac.

Opaque image data handle, matching the 64-bit desktop C ABI.

## WHITE_TINT

The tint uniform for surfaces not lit per frame.

## StagePlan

One Q3 shader stage prepared at level load for the stage shader: its GL
state (as a key and its parts), its image frames, and every uniform that
does not change with time, packed once. Waves, scrolls and moves are
evaluated each frame (`tint`, `tcmods` or `deform_values` left empty).

## QuakeRenderer.open_sky_layers

A made level's two scrolling layers, shared by its sky materials.

## QuakeRenderer.blend

Where between the last two physics ticks this frame falls.

## QuakeRenderer.box_program

The sky box's six quads and their program; the program and streamed
vertices of what lies behind a portal surface.

## QuakeRenderer.chunks

The world in GPU buffers (world_mesh.jac): vertex chunks, each face's
chunk, batches and index run, the surface batches by pass, the index
lists of recent visible sets, and the brush models' groups.

## QuakeRenderer.face_bases

Where each drawn face's vertices begin in its chunk, and how many
it has (for faces packed again in place: refresh_faces).

## QuakeRenderer.curve_bases

Q3 patches that thin with distance (tr_surface.c RB_SurfaceGrid): by
face, the first vertex in its chunk, the errors at which its drawn
columns and rows change, and its index runs by level of detail as
they are first needed. `lod_curve_error` is r_lodCurveError.

## QuakeRenderer.flare_faces

The map's flare surfaces by face, and those among the faces last drawn.

## QuakeRenderer.lit_program

Shader programs, the light style values the lit program reads
(d_lightstylevalue, 1 = 'm'), and what is bound now.

## QuakeRenderer.stage_plans

Q3 shader stages planned at load: by shader, and the draw orders of
draw_layered (opaque stages by stage number then GL state, translucent
shaders in texture order, portal shaders).

## QuakeRenderer.draw_sky

The six-sided sky box around the eye (gl_warp.c R_DrawSkyBox), turned
`angle` degrees about `axis` when the level rotates its sky (Q2
skyrotate: glRotatef by time times the rate): each side's image over its
quad of the box mesh.

## QuakeRenderer.upload

A Quake sky contains a masked foreground and a background
side by side. Composite a static sky rather than exposing the
black mask; scrolling sky layers will come with animation.

Q1 palette fullbrights (the last 32 colours) ignore the
lightmap; alpha 0 marks them for the lit shader.

Nearest sampling preserves the original palette texels; repeat UVs.

## QuakeRenderer.upload_lightmaps

The lightmap atlas, sized from the map: the smallest of world_mesh.jac
LIGHT_ATLAS_SIZES that holds its lightmaps (fit_light_atlas). Q3 stores
each lightmap once, shifted for overbright. Q1 and Q2 keep every light
style layer of a face side by side, raw, so the lit shader scales each by
its style's current value (R_BuildLightMap) and animated or switched
lights need no upload.

A studio level's faces with light styles keep their layers too.

One block per lit face; Q3 faces share their lightmap page's.

## QuakeRenderer.load_programs

Compile the programs this game draws with and point their samplers at
fixed texture slots.

## QuakeRenderer.face_passes

Which surface batches draw face `index` (world_mesh.jac passes): none
for faces that never draw, else its pass and texture, plus a Q3 fog
batch when its fog volume fogs it.

## QuakeRenderer.build_world

Pack every drawable face of the world and its brush models into
static vertex chunks, sorted by surface batch, with each face's index
run; group the brush models' faces by model.

Faces sorted by their first batch, so a batch's faces share chunks.

AutospriteDeform rebuilds each quad as RB_AddQuadStamp's triangles.

A world patch with columns or rows to spare is drawn at the
view's level of detail; one on a brush model keeps them all.

Brush models: each entity model's drawn faces.

## QuakeRenderer.pack_face

Write one face's vertices into a chunk's bytes at `offset`.

## QuakeRenderer.refresh_faces

Pack faces again in place, where only their corners, texture
coordinates or colours have changed (an editor moving brushes): each
goes where it was in its chunk. False, with nothing changed, when one
is not drawn or has another number of corners than it was packed with.

## QuakeRenderer.visible_indices

The index lists of a visible face set: reused while the same set comes
back (Level.visible keeps its lists while the view stays in a leaf),
rebuilt otherwise into the least recently used of three slots.

## QuakeRenderer.gather_curves

tr_surface.c RB_SurfaceGrid's choice of columns and rows for each
patch of a visible set, seen from `eye` along the view's forward axis:
each patch's level of detail from LodErrorForVolume, and, when any has
changed since the set's patches were last gathered, their index lists
again.

Level 0 draws what has no error; each level above, what the
step below it allows.

## QuakeRenderer.update_brushes

Group the brush models' faces by placement for this frame (world_mesh
BrushGroup): models at rest together by entity frame, each moved model
alone, and faces lit per frame or placed apart from their model one by
one. The groups' index lists are rebuilt only when that grouping or a
face's visibility changes; their placements are refreshed every frame.

Moving faces lit per frame (the passion movers): only the single-pass
shader takes their light; Q1 and Q2 samples are white.

Placements (and per-frame light) follow each group's lead face,
drawn between where the last two physics ticks left it.

## QuakeRenderer.hold_placements

A physics tick begins: keep each brush group's placement, which the
frames until the next tick blend from.

## QuakeRenderer.build_animations

Animated textures. Q1 (gl_model.c, R_TextureAnimation): '+0'..'+9'
frames cycle every 0.2 s, and an entity with a frame shows the '+a'..'+j'
alternates. Q2: nexttexinfo chains step at 2 frames a second in the world,
and by an entity's own frame on brush models.

## QuakeRenderer.shown_texture

The texture a face shows now, after its animation.

## QuakeRenderer.frame_texture

The texture `t` shows now on world faces or on a brush model at
entity frame `frame`.

## QuakeRenderer.draw_clouds

Q3 cloud layers on the sky dome (tr_sky.c): each box vertex's direction
meets a cloud sphere cloudheight above a 4096-unit world, and s and t are
the arccosines of that point's direction, before the stage's tcMods,
which the stage shader applies (turb at the cloud sphere point).

## QuakeRenderer.build_cloud_dome

The cloud dome's triangles around the eye, and each corner's point on
the cloud sphere `height` above a 4096-unit world with its arccos texture
coordinates (tr_sky.c MakeSkyVec); they only change with the height. The
dome uploads as a vertex chunk: offsets from the eye, coordinates, and the
sphere point in the normal for tcMod turb.

The box sides and top, as (u axis, v axis, fixed axis) directions.

The top's rows run across it; the sides' from the horizon down to up.

## QuakeRenderer.upload_sky_layers

Quake's sky textures hold a masked front layer (left half, index 0 clear)
beside a solid back layer (right half); each becomes its own texture.

gl_warp.c R_InitSky: clear texels take the back layer's average
colour, so filtering leaves no dark fringe around the clouds.

## QuakeRenderer.upload_layer_pair

A sky's back and front layers as textures.

## QuakeRenderer.upload_open_sky

A made level's sky faces, whatever their material, all take the sky
pass. When its sky is Quake's, the two layers come from the one material
the level chose, split as above out of its colours (the palette's black,
index 0, is what the front layer leaves clear).

## QuakeRenderer.upload_stages

Upload every image of every layered Q3 surface shader stage. A lightmap
stage records -1 (the atlas) and $whiteimage a shared white texture.

## QuakeRenderer.animate_styles

R_AnimateLight: the current brightness of every animated or switched
light style. The lit shader scales each lightmap style layer by it, so
nothing is relit on the CPU.

## QuakeRenderer.bind_chunk

Bind chunk `c` with the index buffer of `buffers`, unless bound.

## QuakeRenderer.begin_batches

Start drawing world batches with `program`: nothing bound yet, the
world placement unknown.

## QuakeRenderer.resume

raylib's batch flush, run by every blend mode change and by
rlDrawRenderBatchActive, unbinds the current program and vertex array:
bind `program` again (its uniforms keep their values).

## QuakeRenderer.place

Place what draws next: the world as the map placed it (`group` -1) or
brush group `group` at its placement; `tinted` programs also take the
group's per-frame light.

## QuakeRenderer.draw_spans

Draw index runs from the world's (`buffers` of a view) or the brush
models' index buffers.

## QuakeRenderer.batch_texture

The texture a batch shows for the world (`group` -1) or a brush group,
after animation.

## QuakeRenderer.draw_batch

Draw one surface batch: the visible world faces, then each brush group
holding some, at its placement. With `textured`, each binds the batch's
texture (after animation) to slot 0; `tinted` programs take a group's
per-frame light. Passes whose order matters (blended ones, shader
stages) draw batch by batch this way.

## QuakeRenderer.draw_opaque_pass

Draw an opaque pass: the world's batches, then each brush group's
batches of the pass at its placement once, since depth testing makes
the order free. Two-sided batches draw with culling off.

## QuakeRenderer.batches_by_pass

The batches holding spans, by pass, in batch order.

## QuakeRenderer.put_vec4s

Set uniforms only when their value changed: a program keeps its
uniforms, so per-stage values that repeat cost no call.

## QuakeRenderer.batch_shown

Whether a batch has anything to draw this frame.

## QuakeRenderer.set_dynamic_lights

The eight dynamic lights as the lit and base shaders read them: where,
how far and what colour, and the light below which a Q1/Q2 surface takes
none of it (Q1 dl->minlight, Q2 DLIGHT_CUTOFF 64).

## QuakeRenderer.draw_lightmapped

Q1/Q2 lightmapped surfaces in one pass: texture, light styles, dynamic
lights and fullbrights (world_mesh LIT_FS).

## QuakeRenderer.draw_q1_sky

gl_warp.c EmitSkyPolys: both Q1 sky layers in one pass (world_mesh SKY_VS).

## QuakeRenderer.draw_open_sky

A made level's sky faces, ahead of the world: Quake's two layers when
its sky is Quake's, else only their depth, over the box and clouds already
drawn behind them. What lies beyond a sky in a made level (rooms the sky is
no wall of, which no original's visibility would have let through) stays
behind it.

## QuakeRenderer.draw_liquids

Liquids and Q2's translucent surfaces, unlit as the originals draw them:
gl_warp.c EmitWaterPolys turbulence per pixel (8 texels of sine sway at
one radian per second), Q2 SURF_FLOWING's scroll, then the 33% and 66%
translucent faces blended over the world.

Q2 flowing surfaces scroll 64 texels every two seconds.

## QuakeRenderer.draw_single_pass

Q3 single-pass surfaces (lightmap or vertex light, alphaFunc, dynamic
lights), then additive shaders over them without depth writes.

A studio level's styled faces sum their layers by these.

## QuakeRenderer.set_view_uniforms

The shared view and fog uniforms of the stage and fog programs.

## QuakeRenderer.plan_stages

Plan every Q3 shader stage for the stage shader (StagePlan) and the
orders draw_layered walks them in.

## QuakeRenderer.plan_stage

A world surface's lightingDiffuse is the light baked into its vertices.

## QuakeRenderer.draw_layered

Q3 layered surfaces, stage by stage (tr_shade.c RB_StageIteratorGeneric):
each stage's image or animMap frame, blend, colour and alpha generators,
texture modifiers and environment mapping, in the stage shader, in the
orders plan_stages worked out.

Portal shaders sort first (SS_PORTAL), over the view rendered through them.

Opaque shaders next, stage by stage across all of them and grouped by
blend state: each later stage only touches pixels where its own
surface won the depth test, so the order between shaders does not
matter, and every state change costs a batch flush.

Translucent shaders last, each stage in order.

## QuakeRenderer.stage_key

The GL state a stage needs, as a key: blended or not, the blend
factors, depth writes, the depth comparison and culling.

## QuakeRenderer.use_stage_state

Switch GL state only when it differs from the current one (tr_backend.c
GL_State); returns whether it switched (and so flushed raylib's batch).

## QuakeRenderer.set_tcmods

A stage's tcMods at this moment as the stage shader's affine steps.

## QuakeRenderer.set_deforms

A shader's deformVertexes as the stage shader reads them.

## QuakeRenderer.draw_stage

One planned stage of one shader over its visible faces.

## QuakeRenderer.draw_portal_backdrop

What lies behind a portal surface before its stages blend over it: the
view rendered through it this frame, sampled in screen space, or black
for a portal whose view was not rendered. Portal surfaces are few and
their deforms run on the CPU (deform_face), so their triangles are
streamed to a small vertex buffer face by face.

Only the side facing the eye: a mirror's own surface lies on the
clip plane of the view rendered through it.

## QuakeRenderer.draw_fog

tr_shade.c RB_FogPass over every opaque surface inside a fog volume, and
over the fog volumes' own surfaces: the fog colour blended by the fog
image's density at RB_CalcFogTexCoords' coordinates (world_mesh FOG_VS),
one-sided surfaces first, then two-sided ones with culling off.

## QuakeRenderer.fog_receiver

Which surfaces take the fog pass (tr_shader.c FinishShader): opaque ones
(FP_EQUAL) and fog shaders' own (FP_LE); translucent and sky shaders do not.
Surfaces whose deforms move them are left out rather than fogged in their
rest pose.

## sky_turn

glRotatef's turn of `point` by `degrees` counter-clockwise about `axis`
(Rodrigues' formula), as R_DrawSkyBox turns a rotating sky.

## sky_matrix

The sky box's placement: centred on `eye` and turned `degrees` about
`axis` as sky_turn turns a point (no turn without an axis or an angle).

## world_attributes

The vertex attributes of a world chunk (world_mesh WORLD_VERTEX_FORMAT) at
the shaders' fixed locations.

## same_placement

Whether two faces of a brush model share a placement and entity frame.

## moved_face

Whether a brush face is away from where the map placed it.

## placed_matrix

A brush face's placement as a model matrix: turned by `turn` about its
pivot `p` (the entity origin), then moved: p + turn(v - p) + motion.

## placement_matrix_at

A translation as a model matrix.

## stage_color

A stage's rgbGen and alphaGen colour at time `seconds` (identity, wave or
const; vertex and the per-vertex alphas come from the shader), quantized to
bytes as the vertex colours were (tr_shade_calc.c RB_CalcWaveColor and
RB_CalcWaveAlpha clamp the wave to 0..1), as red, green, blue and alpha.

## stage_tint

stage_color packed as a vec4.

## packed_tcmods

A stage's tcmod_steps packed for the stage shader: the s rows, the t rows
and the turbs, each a vec4 per step.

## packed_deforms

A shader's deformVertexes packed for world_mesh.jac SHADER_DEFORM_GLSL (at
most four): kind, waveform and spread; the wave (normal's amplitude and
frequency in it); and move's push at time `seconds` or bulge's width, height
and speed.

## fog_density

tr_image.c R_CreateFogImage: 256x32 white texels whose alpha is R_FogFactor,
the density along s thinned by how much of t lies inside the fog, through the
square-root fog table.

## stage_writes_depth

Whether a stage writes depth (tr_shader.c ParseStage's depthMaskBits): one
that does not blend (no blendFunc, or GL_ONE GL_ZERO) or says depthWrite.

## stage_blend

A stage's blending as [blended, source factor, destination factor]. The
first stage of an opaque shader writes without blending.

## tcmod_affine

One tcMod at time `seconds` as an affine map of (s, t): [a, b, c, d, e, f]
with s' = a*s + b*t + c and t' = d*s + e*t + f (tr_shade_calc.c
RB_CalcScrollTexCoords, RB_CalcScaleTexCoords, RB_CalcRotateTexCoords,
RB_CalcStretchTexCoords, RB_CalcTransformTexCoords). Turb is not affine.

## compose_affine

Apply affine `o` after affine `m`.

## stage_affine

A stage's tcMods at time `seconds` folded into one affine map of (s, t):
[a, b, c, d, e, f] with s' = a*s + b*t + c and t' = d*s + e*t + f. Empty
when a tcMod turb makes the result depend on the vertex position.

## tcmod_steps

A stage's tcMods at time `seconds` as the stage shader's steps: each an
affine map (as stage_affine) followed by a turb or not, as [a, b, c, d, e,
f, turb, amplitude, phase + time * frequency]. At most four steps; turbs
beyond the third are dropped.

## fog_adjustment

tr_shader.c FinishShader adjustColorsForFog: for a translucent shader, 1
fades a stage's colour (GL_ONE GL_ONE, GL_ZERO GL_ONE_MINUS_SRC_COLOR), 2 its
alpha (GL_SRC_ALPHA GL_ONE_MINUS_SRC_ALPHA) and 3 both (GL_ONE
GL_ONE_MINUS_SRC_ALPHA); 0 leaves it alone.

## fog_coords

tr_shade_calc.c RB_CalcFogTexCoords for one world point.

## gl_factor

An OpenGL blend factor from its Q3 shader spelling.

## deform_face

tr_shade_calc.c RB_CalcDeformVertexes and the autosprite deforms, applied
on the CPU to a face's placed vertices for this frame (portal backdrops; the
stage shader deforms everything else, world_mesh.jac SHADER_DEFORM_GLSL).

A square billboard of the quad's size with fresh corners.

Keep the long axis; turn the short edges toward the viewer.

## apply_tcmods

A stage's tcMods applied in order to (s, t) at a point (tr_shade_calc.c).

RB_CalcTransformTexCoords: [s t] * [[m00 m01] [m10 m11]] + [t0 t1].
