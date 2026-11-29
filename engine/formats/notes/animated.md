# animated

Shared vertex animation records. Game formats adapt to this render boundary.

## AnimationFrame

One keyframe: its vertices and their normals, either as vectors (MD3) or
as Q1/Q2 lightnormalindex bytes into anorms.h (`normal_indices`), kept as
bytes so a model's thousands of frames hold no normal objects.

## frame_normals

A frame's vertex normals, whichever way the file gave them.

## ShaderWave

A Q3 shader wave (tr_shader.c ParseWaveForm): func(phase + time * freq)
scaled by amplitude around base.

## ShaderWave.shifted

The wave with its phase shifted, as deforms spread it over position.

## TexMod

One tcMod: scroll (a, b), scale (a, b), rotate (a degrees/s), turb and
stretch (their wave).

## Deform

A surface-wide deformVertexes (tr_shade_calc.c RB_DeformTessGeometry):
wave and move sway vertices along the normal or a vector by a wave spread
over position, bulge ripples along the texture's s, autosprite and
autosprite2 turn quads to face the viewer, and normal wiggles the normals
(its wave holds the amplitude and frequency) for wavy environment maps.

## SHADER_CULL_FRONT

tr_local.h cullType_t: which side of a shader's surfaces is drawn ("cull"
with no argument is front-sided; "cull back" draws only the far side).

## ModelStage

One stage of a Q3 shader (tr_shader.c ParseStage). `rgb` is its rgbGen:
identity, wave, const, vertex, diffuse (lightingDiffuse) or entity and
oneminusentity (the drawn entity's shaderRGBA); `alpha` its alphaGen:
identity, wave, const, vertex, portal, specular (lightingSpecular), entity
or oneminusentity. `alpha_test` is its alphaFunc (1 GT0, 2 GE128, 3 LT128)
and `depth_equal` its depthFunc equal: it draws only where the depth buffer
already holds this surface. `cull` and `deforms` are the whole shader's, the
same on each of its stages.

## AnimatedModel

A vertex-animated model. `flags` are the file's own (Q1 MDL EF_ROCKET,
EF_GIB... choose its trail); `baked_light`: its skins already carry its
lighting (Q1 brush pickups' own lightmaps), so the world's is not applied.

## pose

Interpolate indexed positions; UVs stay per triangle corner for texture seams.
