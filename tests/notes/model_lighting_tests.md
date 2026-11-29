# model_lighting_tests

Q1/Q2 model lighting from the world's lightmaps (R_LightPoint), the
per-game shading rules, vertex normals, fullbright skins and baked brush
pickups.

## floor_source

A floor at z = 0 on one node: 32 units square, a 3x3 lightmap in two
style layers (0 and 2), under empty space and over solid.

Colour the first layer: red full, green half, blue none.

## test R_LightPoint finds the lightmap sample straight below and sums its styles

(20, 5): s 20 and t 5 are in sample column 1, row 0.

Row 2, column 2 at the far edge (s 33 lies past the 32-unit extent).

A point already below the floor traces nothing lit.

Liquids and sky have no lightmap: the trace passes through them.

## test Q1 models take R_AliasSetupLighting's clamped ambient and shade light

Sample 70 (row 2, column 0): ambient and shade both 70.

The shade light comes from lightvec (-1, 0, 0): faces toward +x.

Bright: ambient held to 128, the two together to 192.

A drawable's light is held while it stands and the light does not change,

and rebuilt when it moves, the styles change or the dynamic lights do.

Dark: never below LIGHT_MIN, but the gun is lit at least 24.

A dynamic light adds its radius less its distance to the ambient light.

A map without light data lights everything fully (255: clamped).

## test Q2 models take coloured light, render flags and shadedots by yaw

Sample 20 in the first layer: red 20, green 10, blue 0, over 255, doubled.

Yaw 0 uses shadedots row 0: the shade vector (1, 0, 1) normalised.

30 degrees is row 1 (22.5 degrees); -30 wraps to row 15.

shadedots: facing the vector doubles the light, facing away keeps
1 - 13/44 of it.

RF_FULLBRIGHT is full light; RF_MINLIGHT keeps at least 0.1.

RF_GLOW: 0.1 sin(7t), never below 80%.

A dynamic light adds (intensity - distance) / 256 of its colour.

## test Q3 dynamic lights add directed light and turn it toward them

DLIGHT_AT_RADIUS 16 * 300^2 / 64^2 of red.

## test MDL and MD2 frames carry their anorms vertex normals

One 2x1 skin: an ordinary colour and a fullbright one.

The colormap leaves indices 224-255 unlit: alpha 0 marks them.

Past the table (corrupt files) there is no normal.

## test Q1 brush pickups bake their own lightmaps between samples

Halfway between columns 0 and 1 on row 0: 32, in both layers, at 'm'.

Past the last sample it holds the edge.

## solid_bake

A bake `width` x `height` whose every texel is `shade`.

## test a brush pickup's baked faces share one skin, bordered and apart

Every face sits inside the skin with its border, and no two overlap.

A face's texels, and the border around it, carry its own image.
