# models

One renderer for adapted vertex-animated models, with explicit GPU ownership.

Models animate on the GPU, as modern ports do (ironwail's alias shader,
ioquake3 opengl2's vertex animation): at upload every surface's keyframes go
into one RGBA32F texture (position, and the normal packed into w) and every
triangle corner into a static vertex buffer holding its keyframe texel and
texture coordinates. Per draw the CPU sends only uniforms: the two frames and
their blend, the model's placement, its lighting and tint. The vertex shader
lerps position and normal, pushes a powerup shell out along the normal, maps
environment stages and computes the light grid (or Q1/Q2 shade) colour; the
fragment shader multiplies the skin by it. QP_RENDER_LEGACY=1 keeps the old
CPU pose and immediate-mode drawing for comparison.

raylib's immediate batch, for the legacy path (draw_immediate).

## MODEL_FRAME_ROW

Keyframe texels per row of a model's frame texture: a surface's frames are
laid out one after another and wrap at this width (GL_MAX_TEXTURE_SIZE is
at least 4096 on every GL 3.3 target raylib supports).

## MODEL_NORMAL_STEPS

Octahedral normal packing: 12 bits per axis, both held exactly in one float.

## MODEL_VERTEX_SHADER

Every corner reads its two keyframes from the frame texture, lerps them
(position, and the normal when the format has one), runs the shader's
deformVertexes in model space (world_mesh.jac SHADER_DEFORM_GLSL: powerup
shells pushed out along the normal, waving flags and wings, sprites turned to
the viewer) and places the result with the model's axes. `quad` marks the
corners of autosprite surfaces (corner number, the other vertex of its short
edge, its sprite_quad code plus 1, and whether the surface is made of quads):
their quads are read whole from the frame texture each frame. u_draw: [0..2]
the forward/left/up axes with the origin in w, [3] frame A, frame B and blend,
[4] ambient and whether it glows (Q2 RF_GLOW, lighting.jac
glow_pulse, directed light following ambient), [5] directed and opacity,
[6] light direction (in world space) and the share of directed light on
faces turned away, [7] the eye in model space and the time. u_stage: the
texture coordinates (0 the model's, 1 tcGen environment, 2 tcGen vector by
u_tcv), the colour mode (0 the stage's colour, u_color, its rgbGen and
alphaGen at this time; 1 lit, rgbGen lightingDiffuse with u_color's alpha;
2 fog), whether the skin's alpha marks fullbright texels (Q1) rather than
opacity, and the number of texture steps. u_gen: whether alpha is alphaGen
lightingSpecular (tr_shade_calc.c RB_CalcSpecularAlpha, in model space as
there, with its fixed light origin) and the stage's alphaFunc (1 GT0, 2
GE128, 3 LT128), which the fragment shader tests. The steps
are the stage's tcMods at this time folded by quake.jac tcmod_steps: each an
affine map (u_tcS, u_tcT rows) then maybe a turb (u_turb: on, amplitude,
phase), which tr_shade_calc.c RB_CalcTurbulentTexCoords takes from the
model-space position. u_fog: tr_main.c fog texture coordinates as quake.jac
fog_coords computes them, and the fog colour.

## MODEL_PLAIN_STEPS

The texture steps of a stage without tcMods: one identity map.

## ModelGpu

The shared model program, the pass state while one is open (a scene's
draws share one program bind) and the uniform scratch buffers.

## models_legacy

QP_RENDER_LEGACY=1: pose on the CPU and draw through immediate mode.

## begin_model_pass

Open a model pass: one program bind and view-projection for the draws that
follow, until end_model_pass. Draws made outside a pass open their own.

## open_model_pass

Open a model pass unless models draw the legacy way; True when opened.

## end_model_pass

Close the model pass, leaving raylib's alpha blending and texture slot 0.

## model_blend

Switch the GL blend factors inside a pass only when they change (opaque
stages replace, GL_ONE GL_ZERO). A change flushes raylib's batch, which
unbinds every program and vertex array, so the model program and `mesh` are
bound again.

## model_cull

Draw the side of the triangles a shader's cull names (tr_shade.c
GL_Cull): the front, the back alone, or both.

## model_normal_code

Pack a unit normal into one float: octahedral coordinates, 12 bits each.
-1 marks a vertex without a normal.

## model_normal_decode

The normal a model_normal_code holds, as the vertex shader unpacks it.

## ModelKeyframes

A model's keyframes as texels: surface s's frame f vertex v sits at texel
bases[s] + f * vertices[s] + v, in rows of MODEL_FRAME_ROW. `frames` is the
frame count every drawn surface has.

## pack_model_keyframes

The packed code of each anorms.h normal, for frames that index them.

## MODEL_CORNER_STRIDE

One corner record: four floats, then the four `quad` bytes.

## ModelCorners

Every surface's triangle corners as vertex records: the corner's texel in
frame 0, the surface's vertices per frame (the stride to later frames), its
texture coordinates and, on a surface of quads an autosprite or autosprite2
shader turns (surface_sprite), its `quad` bytes. Alias model file triangles
wind clockwise; the records keep the immediate path's reversed (CCW) order.
An autosprite surface's quads are triangulated as tr_surface.c
RB_AddQuadStamp does. Surface s's corners are `counts[s]` records from
`firsts[s]`.

## surface_sprite

Which sprite deform turns a surface's quads: "autosprite", "autosprite2" or
"" (tr_shade_calc.c takes every four vertices and six indices as a quad; a
surface that is not made that way is left as it is).

## pack_model_corners

RB_AddQuadStamp: corners 0 1 3 and 3 1 2 of each quad.

A stamped quad's texture coordinates come from its corner.

## UploadedStage

One stage of a model surface on the GPU: its image frames and the stage
it came from (its tcMods and colour run per draw), with the GL state
tr_shader.c ParseStage gives it worked out once: blend factors, whether it
writes depth (unblended stages and `depthWrite` ones), which side it draws,
whether it is lit (rgbGen lightingDiffuse, and a skin without a script),
its u_gen and its shader's deformVertexes (packed once unless a move makes
them follow time). `fullbright`: the skin's alpha marks Q1 palette
fullbright texels, which light leaves alone.

## UploadedStage.plan

Work out the stage's GL state and fixed uniforms from its source.

A colour that neither waves nor follows the entity never changes.

## UploadedStage.tint

u_color: the stage's colour at `seconds` (quake.jac stage_color), or
the drawn entity's shaderRGBA for rgbGen and alphaGen entity
(tr_shade_calc.c RB_CalcColorFromEntity and its OneMinus twin).

## MODEL_NO_GEN

u_gen of the fog pass: no specular alpha, no alphaFunc.

## MODEL_ENTITY_COLOR

A drawn entity's shaderRGBA when its caller sets none (refEntity_t is
cleared: rgbGen entity stages draw black).

## steady_push

How far a shader's standing waves (deformVertexes wave with no frequency,
the powerup shells') push its vertices out along their normals.

## upload_skin

Upload a skin or stage image: an encoded picture from the archives, or
RGBA pixels (Q1 and Q2 skins, the white image).

## ModelRenderer.upload

A skin without a shader script is lit (tr_shader.c
R_FindShader's implicit rgbGen lightingDiffuse stage).

clampMap: GL_TEXTURE_WRAP_S/T to GL_CLAMP_TO_EDGE.

## ModelRenderer.upload_frames

Keep the model's keyframes and corners on the GPU (see the module doc).

## ModelRenderer.draw

Draw one pose of the model: frames `first` and `second` blended by
`blend`, placed at `origin` turned by `yaw` (or the full `basis`), lit by
`illumination`, and fogged, faded or drawn with an `overlay` shader
(powerup shells, pushed out by their own deformVertexes).
Each stage draws with its own GL state (tr_shade.c
RB_StageIteratorGeneric); `entity_color` is the entity's shaderRGBA for
rgbGen and alphaGen entity.

A model-space direction (Q2's shade vector) turns with the model.

A fading model (Q2 RF_TRANSLUCENT) blends its unblended stages.

RB_FogPass over the model's opaque surfaces inside a fog volume.

## ModelRenderer.set_fog

quake.jac fog_coords as u_fog: s runs along the view `forward` over
eight fog depths, t across the fog surface (tr_main.c RB_CalcFogTexCoords).

## ModelRenderer.draw_immediate

The CPU path (QP_RENDER_LEGACY=1): pose every vertex and send it
through raylib's immediate mode. It draws each stage's blend, culling,
colour, light and tcMods, and a shell's steady push along the normals;
alphaFunc, lightingSpecular and the other deforms need the model shader
and are left out.

A fading model (Q2 RF_TRANSLUCENT explosions) blends its opaque skins.

A custom shader (Q3 powerup shells, invisibility) replaces every
surface's stages, its vertices pushed out along their normals.

A full model frame is applied component-wise, like the yaw rotation.

Alias model file triangles wind clockwise; rlgl expects CCW.

RB_FogPass over the model's opaque surfaces inside a fog volume.

## model_fog

tr_main.c R_ComputeFogNum: the first fog volume the model's bounding sphere
overlaps.

## ModelScene.draw

One program bind for every model (the legacy path draws immediately).

## ModelScene.draw_models

Draws are lit from their light_origin: an entity's simulation position,
or the one a rig's parts share (RF_LIGHTING_ORIGIN), lit once for all.
