# studio_camera_tests

## test the ray through a point of the view lands back on that point

The top edge of the view is half the view angle above the line of sight.

## test an orthographic view maps screen units to world units and back

800 units across 200 screen units: four units each.

The line through a point of the view lands back on it at any depth.

A perspective camera's lines all start at its eye.

## test an orthographic view pans by screen units, zooms within limits and frames

Dragging right by 50 at two units each slides the view 100 to the left.

## test the camera swings round a point at its distance, and faces a point from another

Looking along +y, level.

A quarter round: facing -x from the +x side, as far off as before.

Up over it: the pivot stays dead ahead.

From below, looking up, as far as the camera tips.

A point to face that is where it stands changes nothing.

## test a view held to a band of depth leaves out what lies wholly outside it

Not held to a band, a view shows everything.

What only reaches into the band is in it.

The side view looks along -x: its band is still in the world's x.

A camera with perspective has no band.

## test an orthographic view turned off the axes is oblique, and measures depth along its sight

A box about the origin is in the band; one far along the line of sight is not.
