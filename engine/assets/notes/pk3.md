# pk3

Q3's PK3 archives in precedence order, and the shader scripts in them: the
stages, deforms, fog, portal ranges and sky parts the world and model
renderers draw each material with.

## Pk3Assets.trace

QP_ASSET_TRACE=<file>: every name read is appended to it with the
archive it came from (which assets a level really draws on).

## Pk3Assets.parse_shaders

Discard comments before tokenizing braces, preserving line-based directives.

## Pk3Assets.model_stages

A model shader's stages with their images loaded, for the model
renderer (render/models.jac), or none when the name has no script, the
script has no stages (the model then draws nothing of it, see
`model_hidden`) or it uses a directive the parser does not know.
`$whiteimage` and `$lightmap` are white on a model, which has no lightmap
(tr_shader.c ParseStage). Each stage carries the shader's cull and
deformVertexes.

## Pk3Assets.model_blockers

Why a scripted model shader draws as its plain skin instead of its
stages: the directives the parser does not know and the images the
archives lack. Empty when it draws.

tr_shader.c ParseStage fails a shader whose image is not found.

## Pk3Assets.model_hidden

Whether a model surface with this shader is not drawn at all: a script
without stages (hunter's harpy_f, `surfaceparm nodraw` alone) fails
tr_shader.c ParseShader, and the default shader FinishShader leaves in
its place has no stage to draw.

## Pk3Assets.surface_stages

The ordered stages of a BSP surface shader, images loaded, when the
shader needs more than the one-pass base-times-lightmap drawing: animated
maps, texture modifiers, waves, extra blended layers or vertex colour.

Skies keep their sky-box drawing; their cloud layers belong on the dome.
Back-sided surface shaders (a few fog and darkness volumes) keep the
one-pass drawing too.

## Pk3Assets.portal_range

A portal shader's range (tr_shader.c portalRange), or -1 when the shader
is not a portal.

## Pk3Assets.fog_parms

A fog shader's fogParms as [r, g, b, distanceToOpaque], or [] when the
shader sets none.

## Pk3Assets.is_sky

Whether a shader is a sky's (`skyparms` or `surfaceparm sky`).

## Pk3Assets.sky_parts

A sky shader's far box (six images, or none), cloud height and cloud
stages with their images loaded (tr_shader.c ParseSkyParms).

## Pk3Assets.surface_deforms

The deformVertexes of a layered surface shader.

## file_key

The name a file is found by: files.c FS_FilenameCompare matches names
whatever their case, and a backslash as a slash.

## white_texture

tr_image.c tr.whiteImage: one opaque white texel.

## default_texture

tr_image.c R_CreateDefaultImage, the default shader's image: a 16-texel
dark box with a white border, to show the mapping coordinates.

## layered_material

Whether a surface shader needs layered drawing: anything beyond one base
stage, alone or multiplied with the lightmap, with no motion or colour.
