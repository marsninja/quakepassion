# fog_tests

## test Q3 fog shaders, density and coordinates follow the original renderer

A zero distance is clamped to one, as R_LoadFogs does.

R_FogFactor: nothing before the bias or outside t's band, full at 1/8 of s.

A pool of fog below z=0: the visible surface faces up, its normal into the fog is -z.

From outside: a point 100 below the surface is half-way through the depth
from the eye, so t keeps 30/32 of that fraction.

Above the fog surface nothing is fogged.

From inside, anything in the fog gets the full t.

adjustColorsForFog only for translucent shaders, by blend.

R_ComputeFogNum: a model whose bounding sphere dips into the fog is fogged.

## test tcMod transform and tcGen vector follow tr_shade_calc.c

s' = s*m00 + t*m10 + t0, t' = s*m01 + t*m11 + t1.

## test folded tcMods match applying them one by one

Turbulence depends on the vertex, so it keeps the per-vertex path.
