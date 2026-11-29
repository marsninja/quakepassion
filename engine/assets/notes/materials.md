# materials

Initial ordered Q3 model shader stages; archive/image resolution stays separate.

## wave_at

A wave's func base amplitude phase frequency, starting at token i.

## blend_factors

GL blend factor names in their canonical spelling.

## parse_stage_token

Parse one stage keyword starting at token i; returns the index of its last
argument (tr_shader.c ParseStage). Keywords with an argument this parser does
not know are listed in `material.unsupported`.

tcGen vector ( sx sy sz ) ( tx ty tz ), parentheses spaced or not.

alphaGen portal <range>: opaque at the range, clear up close.

Models and surfaces both run every tcMod below (quake.jac
tcmod_steps), so none is advanced.

lequal is the default; the original warns about anything else.

## material_name

tr_shader.c generateHashValue: case and either slash name one shader
(models\weapons2\... is models/weapons2/...).

## model_materials

tr_shader.c ParseShader: any other argument is warned about and
leaves the shader front-sided.

skyParms <farbox> <cloudheight> <nearbox>

fogParms ( r g b ) distanceToOpaque, parentheses spaced or not.

deformVertexes normal <amplitude> <frequency>
