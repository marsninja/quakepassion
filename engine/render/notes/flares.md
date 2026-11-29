# flares

Drawing Q3 light flares (tr_flares.c RB_RenderFlares): each flare a view's
WatchFlares walk left lit is one additive quad of the flareShader's image,
facing the camera, nearly the same size on screen at any distance, over
everything in the view (the original draws them in screen space once the
view is done). The view weapon, drawn afterwards, covers them.

`ViewLens` is the walk's lens on a view being drawn: a point's place comes
from rlgl's matrices, as R_TransformModelToClip has it, and the scene's
depth there from the depth buffer, read back a pixel a flare as
RB_TestFlare does. The view through a portal or mirror draws its own
flares into its own image, with its own lens.

## FlareCvars

tr_init.c: flares are off unless r_flares is set; r_flareSize is the part
of a flare's size that does not shrink with distance (in 640ths of the
view's width) and r_flareFade how fast one fades in and out, per second.

## flare_fog

How much of a flare's colour the fog volume it lies in lets through
(tr_shader.c: an additive shader's colours are modulated by fog, as
RB_CalcModulateColorsByFog does), 1 outside fog. The original takes the fog
at the corners of the flare's quad, which RB_RenderFlare gives in window
coordinates but RB_CalcFogTexCoords reads as world ones; here it is the fog
at the light itself, seen from `eye` along `forward`.

## flare_reach

How far a flare's quad reaches from its centre, in world units at its
`depth`, to cover what RB_RenderFlare draws: viewportWidth * (r_flareSize /
640 + 8 / depth) pixels each way, a view `tan_x` wide at unit depth.

## ViewLens

A view's lens from its matrices: `combined` is the view-projection
matrix, `modelview` and `projection` its two halves.

## ViewLens.place

R_TransformModelToClip and RB_AddFlare's clip test: off screen unless
the point's clip coordinates lie inside the view's volume on all three
axes.

## ViewLens.depth_from

RB_TestFlare's screenZ: how deep along the view the surface is whose
depth buffer value at `spot` is `value` (0 near, 1 far). The original's
form holds for a plain perspective projection; this one also takes the
slanted near plane a portal view is clipped with.

## FlareRenderer

`adds`, `tests` and `renders` count the last view's flares as the
original's c_flareAdds, c_flareTests and c_flareRenders do.

## FlareRenderer.declare

Register the flares' cvars.

## FlareRenderer.upload

Take the level's flare image (the flareShader's map), if it has flares.

## FlareRenderer.draw

Walk the world's flares for the view being drawn (its matrices are
rlgl's current ones and its scene is in the depth buffer) and draw the
lit ones through `quads`. `shown` holds the flare faces among the view's
visible surfaces, `eye` and `forward` are the view's, `now` the time in
seconds and `portal` says it is the view through a portal or mirror.

The quads face the view; a mirror's flipped projection flips them
with everything else.
