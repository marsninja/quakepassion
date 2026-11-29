# lighting

Static light graph, shadow queries and interpolated model illumination.

## Lamp.linear

light.c SingleLightFace: what is left of the light falls off in a
straight line and half of it ignores the angle it strikes at.

## Illumination

How a model is lit: an ambient colour plus a directed colour scaled by
how squarely a vertex faces `direction`. Faces turned away take `rear` of
the directed light, times the (negative) cosine: Q2's shadedots darken the
far side a little (r_avertexnormal_dots, 1 + 13/44 cos there) where Q1 and
Q3 leave it at the ambient light. A `model_space` direction turns with the
model (Q2's shadevector), else it is fixed in the world. Colours are in
the renderer's scale, 1 the texture's own colour.

## Illumination.at

The light at `seconds`: RF_GLOW's pulse (`glow_pulse`) applied to a
glowing model's light, which the model shader otherwise applies.

## Illumination.shade

The light on a vertex whose normal (in the direction's space) is
`normal`.

## glow_pulse

Q2 RF_GLOW (gl_mesh.c R_DrawAliasModel): bonus items pulse by 0.1 sin(7t)
of full light, never below 80% of their own; `light` is in the renderer's
doubled scale. The model shader applies the same pulse.

## MODEL_LIGHT_VIEW

Render flags that change how a model takes light: the view weapon (Q1
R_DrawViewModel lights it at least 24; Q2 marks it RF_MINLIGHT, Q3
RF_MINLIGHT), Q2 renderfx RF_MINLIGHT, RF_FULLBRIGHT and RF_GLOW (bonus
items pulse), and Q1 brush pickups whose skins carry their own lightmaps.

## QUAKE_LIGHT_MIN

r_alias.c LIGHT_MIN: no Q1 model vertex is lit below it.

## QUAKE2_SHADE_REAR

Q2 r_avertexnormal_dots: a normal facing away from the shade vector keeps
1 + 13/44 cos of the light (the table's far side, as MH's GLSL reproduces it).

## LightSpot

Where a trace straight down from a point first meets a lit world surface
(RecursiveLightPoint): the face, and the offset of the lightmap sample under
the point in each of its style layers. No face (-1): the trace left the
world without striking one.

## LightPointSource

The light a Q1 or Q2 world's lightmaps give points (r_light.c and
gl_light.c R_LightPoint): the lightmap sample on the first lit surface
straight below, each style layer scaled by its style's current value. A
level supplies the trace through its BSP tree (`trace`, abstract so it
dispatches to the level module's implementation); traces are cached by
point, since most models rest where they stand.

## LightPointSource.trace

The first lit surface straight below `point`.

## LightPointSource.light

The raw light at `point` (lightmap bytes times style values, per
channel; a mono Q1 lightmap fills all three), or None when the trace
strikes nothing. A surface without samples is black.

## LightPointSource.light_at

The raw light of a traced `found` spot under the style values.

## shift_light

How baked light brightens a surface. Q3 stores lightmaps, vertex light
and its light grid at a quarter of full range (r_mapOverBrightBits 2) and
R_ColorShiftLightingBytes shifts them up, scaling an overflowing colour back
as a whole rather than saturating each channel to white. Q1 and Q2 light is
doubled and clamped.

## LightGrid

Q3's light grid (tr_bsp.c R_LoadLightGrid): a lattice of `size` cells
over the world model's bounds, each point holding an ambient and a directed
colour, shifted like the lightmaps, and the direction the light comes from.
Models are lit from it as tr_light.c R_SetupEntityLighting does.

## LightGrid.sample

R_SetupEntityLightingGrid: blend the eight surrounding points, leaving
out those inside walls (all black), scale ambient light by r_ambientScale
0.6, add the minimum light of 32 and keep ambient light in range.

## load_light_grid

Read a Q3 light grid lump for a world spanning `mins` to `maxs` with the
worldspawn `gridsize`. None when the lump does not match the lattice (as
the original warns and lights models without it).

The direction as latitude and longitude bytes (256 steps a turn).

## FlashLight

A dynamic light this frame (cl_dlights, Q2 V_AddLight, Q3
trap_R_AddLightToScene): where it is, its colour (Q1 lights are white), its
radius (Q2 calls it intensity) and, for Q1, the minimum light it adds to a
surface before it cuts off (dl->minlight).

## ModelLight

Probe regions are chosen through a coarse floor-plan grid, so interpolation
stays inside one room or corridor and never blends through a wall.


One drawable's model light, reused while nothing it depends on changes:
where it stands, its shade row and flags, the light style values (their
table and serial) and the dynamic lights (their version). It lives with the
thing drawn, so a model standing still is lit once per change of light
instead of being looked up by position every frame.

## ModelLight.spot_origin

The lightmap sample traced below `spot_origin` (R_LightPoint): a
change of light styles or dynamic lights recombines it untraced.

## Lighting

Q1/Q2 levels light models from their lightmaps instead (`point`, with the
light style values `styles` shared with the world renderer), Q3 levels from
their light grid.

## Lighting.dynamic_version

Counts replacements of `dynamic`, so held model light knows it.

## Lighting.set_dynamic

Replace the dynamic lights.

## Lighting.sample

The light grid or probe light at `point`, with the dynamic lights.
Q3 adds each to the directed light (tr_light.c R_SetupEntityLighting:
DLIGHT_AT_RADIUS 16 times the radius squared over the distance squared,
no nearer than DLIGHT_MINIMUM_RADIUS 16, turning the light's direction
toward it); probes add a soft ambient glow.

## Lighting.light_model

How a model at `origin` is lit, turned `yaw` degrees, with MODEL_LIGHT
`flags`: Q1 and Q2 from the lightmaps below it, Q3 from its light grid,
Passion from its probes (16 units up). With `held`, the drawable's own
ModelLight, the light is reused until something it depends on changes.

Q2 R_LightPoint's shadedots row, (int)(angles[1] * SHADEDOT_QUANT /
360) & (SHADEDOT_QUANT - 1); only Q2 shades by it.

## Lighting.point_light

R_LightPoint below `origin` under the current styles, tracing only
when the drawable has moved since its held spot was traced.

## Lighting.quake_model_light

Q1 (WinQuake r_main.c R_DrawEntitiesOnList, R_DrawViewModel and
r_alias.c R_AliasSetupLighting): ambient and shade light both start at
R_LightPoint (the gun at least 24); each dynamic light adds its radius
less its distance to the ambient light; ambient is held to 128 and the
two together to 192, and nothing falls below LIGHT_MIN. The shade light
comes from lightvec (-1, 0, 0): faces turned toward +x brighten. A light
level L shows as the colormap row a wall lit L shows, so both use the
renderer's scale (2L/255).

## Lighting.quake2_model_light

Q2 (ref_gl gl_mesh.c R_DrawAliasModel, gl_light.c R_LightPoint): the
coloured lightmap light below (gl_modulate 1), plus each dynamic light's
intensity less its distance, over 256, in its colour; RF_FULLBRIGHT is
full light, RF_MINLIGHT keeps at least 0.1, RF_GLOW pulses (`glow`, see
glow_pulse). Vertices take that light times shadedots: table `row` for
the yaw in sixteenths of a turn, as the normal faces its shade vector.
Light is doubled to the renderer's scale as the lightmaps are.

## Occluder

Shadow queries are pluggable: collision traces by default, or any faster
exact test a level source can offer for its own geometry.

## TraceOccluder.visibility

A clear central ray means a fully visible emitter; otherwise two
deterministic offset samples soften the shadow edge.

## shade

A modest nondirectional component keeps model backs readable.
