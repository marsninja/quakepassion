# flare_tests

Q3 light flares: the world's flare nodes, the view's walk over them and
the lens the walk sees them through.

## PlainLens

A view from `eye` along +x, one unit wide and 0.5625 tall each way at
unit depth, with the scene `scene` deep everywhere.

## lamp_world

A world with one flare 200 units ahead of the origin, facing back at it.

## watch

Walk `world`'s flares for frame `frame` at `now` from `eye` looking along +x.

## test flares are off by default and sized as the original sizes them

RB_RenderFlare: width * (r_flareSize / 640 + 8 / depth) pixels each way.
In a view one unit wide each way at unit depth, a pixel at depth d is
2 d / width units.

The fixed part keeps its size on screen; the rest shrinks with distance.

## test a flare in view fades in over a seventh of a second and is dimmed as it turns away

RB_TestFlare: just seen, it starts a millisecond into its fade.

Seen square on, the flare keeps its colour.

Off its normal it has the cosine of the angle left (a 3-4-5 triangle).

Seen from behind the light surface it has no colour left.

## test the depth buffer hides a flare, whatever stands in front of it

RB_TestFlare: the scene at its pixel is within 24 units of the flare.

Something 50 units nearer than the light is drawn over it (a wall, a
door or a model: the test only sees depth). It fades from that moment.

It moves away: the flare fades in again.

## test a flare that leaves the view is tested one frame more, then thrown out

Not among the visible faces: added last frame, it is still tested where
it was (RB_RenderFlares keeps addedFrame >= frameCount - 1).

The frame after, it is gone.

Back in view it fades in again from nothing.

Off to the side of the view (RB_AddFlare's clip test) and behind the eye
it is not added.

## test the view through a portal keeps its own sight of a flare

flare_t inPortal: the mirror's view of the same surface starts its own fade.

Hidden in the main view, it stays lit in the mirror.

## test a sight fades out when hidden and comes back when it is seen again

A frame missed: added again, it starts hidden and long faded.

## perspective_lens

A view down -z (rlgl's eye space) with a 90 degree field of view, near
plane 4 and far plane 4096, as raylib's perspective matrix has it, and its
eye `back` units up +z from the origin.

The two multiplied: the translation only reaches the third and fourth rows.

## test the view's lens places a point as the clip transform does and reads depth back to distance

300 units ahead of the eye, 150 to the right and 75 up: half way and a
quarter of the way across a view as wide as it is deep.

RB_AddFlare's clip test: outside the view on any axis, or behind the eye.

RB_TestFlare's screenZ: the depth buffer's value for a surface 300
units deep reads back as 300.

Nothing drawn (the far plane) is far behind any flare.

A portal view's slanted near plane changes the third row; a surface 300
deep at this place still reads back as 300.

## test a flare in a fog volume is dimmed by the fog between it and the eye

A fog 256 units to opaque, with no surface of its own.

Past the fog's depth nothing of the flare is left.
