# flares

Q3 light flares (tr_flares.c): the glare a bright light leaves in the eye.

A map's flare surfaces (MST_FLARE) hold no geometry, only a point on a light,
its colour and the way it faces. Each is a `LightFlare` on the world; once a
view `WatchFlares` walks them as RB_AddFlare, RB_TestFlare and
RB_RenderFlares do: a flare among the view's visible surfaces and on screen
is added, tested against the depth of what was drawn at its pixel, and faded
up or down over a moment so it never pops.

The walk asks the view two things through a `FlareLens`: where a point falls
on screen (RB_AddFlare's transform and clip test) and how deep the scene
drawn there is (RB_TestFlare's qglReadPixels of the depth buffer). The
renderer's lens answers from the frame's matrices and depth buffer
(engine/render/flares.jac), so a wall, a door or a model in front of a light
hides its flare.

A flare is kept apart for the main view and for the view through a portal
or mirror (flare_t inPortal): each has its own `FlareSight`.

## FLARE_DEPTH_SLACK

RB_TestFlare: how much nearer than the flare the scene may be before it
hides it.

## FlarePlace

Where a flare's point falls in a view (RB_AddFlare's windowX, windowY and
eyeZ): across and up the view from -1 to 1, and how deep along it.

## FlareLens

The view a frame's flares are seen through. `place` is where a world point
falls in it, off screen when it is outside the view's clip volume
(R_TransformModelToClip and RB_AddFlare's clip test); `scene_depth` is how
deep along the view the scene drawn at that place is (RB_TestFlare).

## FlareSight

What flare_t keeps for a flare in one view from frame to frame: the frame
it was last added in, whether its last test saw it, when that changed, how
bright it draws, and its last colour (dimmed as the light turns away) and
place.

## FlareSight.add

RB_AddFlare: the flare is in view this `frame` at `spot`, coloured
`shade`. One that was not added last frame starts hidden and long faded,
so it fades in from nothing.

## FlareSight.settle

RB_TestFlare: `seen` is this frame's depth test. The intensity climbs
from the moment the flare came into sight and falls from the moment it
was hidden, at `rate` (r_flareFade) a second.

## LightFlare

One flare surface (tr_bsp.c ParseFlare): the point on the light, its
colour, the way it faces and the fog volume it lies in, and how the main
view and the view through a portal last saw it.

## LightFlare.shade_from

RB_AddFlare's colour from `eye`: the light's, faded down as its
surface turns away from the viewer.

## seed_flares

Give the world a LightFlare for each of a map's flare surfaces.

## WatchFlares

One view's pass over the world's flares. `shown` holds the flare faces
among the view's visible surfaces and `portal` says the view is the one
through a portal or mirror; `lit` collects the flares to draw, each with its
sight's `intensity`, `shade` and `spot` set. `adds` and `tests` count as the
original's c_flareAdds and c_flareTests do.

## WatchFlares.watch

RB_RenderFlares throws out a flare that was added neither this
frame nor the last; one added last frame is still tested where it
was, and so fades rather than vanishing as it leaves the view.
