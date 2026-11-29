# lightfx_render_tests

Render-side pieces of the lighting and effects work that need no window:
the rotating Q2 sky, model texture steps, particle records and the
teleporter pad's sparkle.

## test the sky box mesh is six quads laid out as st_to_vec maps them

The axis the side stands along, and on which side of the eye.

s runs with the texture's u and t against its v.

The first side faces +x with the image's top edge up.

## test model stages without tcMods take one identity texture step

A turb splits the steps: rotate, then the turb, then what follows.

## test a teleporter pad sparkles eight green specks a client frame

A frame drawn again at the same effect time is the same client frame.

However far the clock moved, one drawn frame is one client frame.

Other fixtures sparkle nothing.
