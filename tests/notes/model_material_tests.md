# model_material_tests

## shader_archive

An archive of empty images named `images`, with `scripts` parsed.

## planned_stage

A stage as the model renderer plans it.

## test rocket flare materials retain additive blending and two sided culling

tr_shader.c ParseShader: back, backside and backsided draw the far side
only; any other word is warned about and leaves the shader front-sided.

## test explosion shaders keep their waved colours and clamped maps, which models draw

Half way through its 1.5 Hz inverse sawtooth the plasma burst is at half light.

## test model shaders draw lit, alpha-tested, specular, custom-blended and entity-coloured stages

$whiteimage lit by the light grid, then the skin multiplied in with
its shine in alpha (GL_DST_COLOR GL_SRC_ALPHA).

alphaFunc and depthWrite on a two-sided, lit stage.

rgbGen entity: the drawn entity's shaderRGBA, black unless it is set.

cull back draws the far side; its colour never changes.

A blended stage writes depth only with depthWrite; alphaGen oneMinusEntity.

## test world stages keep their alphaFunc, depth writes and depthFunc equal

A scaled grate, lit only where its alpha test passed.

Three turning alpha-tested layers, each writing depth, then the light over all of them.

tr_shader.c ParseStage: a stage that does not blend writes depth, whichever it is.

A blended stage writes depth only when it says depthWrite.

The stage shader discards what the alphaFunc rejects, so it writes no depth there.

Model stages carry the comparison too.

## test a skin without a script is lit and a script without stages hides its surface

Stages without rgbGen are full bright (CGEN_IDENTITY_LIGHTING), not lit.

## test model shaders carry their deformVertexes, normal included, to every stage

Packed for the shared deform shader: kind 6, the amplitude and frequency
where the wave's are.

A static shader's deforms are packed once; a move's follow time.

## test a surface that names no shader takes the default image

R_CreateDefaultImage: 16 texels square, value 32 inside a white border.
