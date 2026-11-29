# camera

The studio's free camera, and the geometry of looking through it: the ray
under a point of its view and where a world point lands on screen.

## EditCamera.fov

The vertical view angle, in degrees (the renderer's).

## EditCamera.span

Above zero the camera is orthographic: this many world units fit
the view's height, and everything along the line of sight shows.

## EditCamera.bounded

An orthographic view held to a band of depth: what lies wholly
outside `depth_low` to `depth_high`, measured along the axis the
view looks along, is out of it.

## EditCamera.depth_axis

The axis depth is measured along: the world's own when the view looks
along one (z for a view from above, whichever way it faces), else the
line of sight.

## EditCamera.oblique

Whether an orthographic camera looks along none of the world's axes.

## EditCamera.out_of_depth

Whether a box lies wholly outside the band of depth the view is held to.

## EditCamera.turn

Turn by angles in radians, without rolling over the poles.

## EditCamera.orbit

Swing round a point by angles in radians, at the distance the camera
stands from it and facing it.

## EditCamera.look_from

Stand at a point and face another.

## EditCamera.fly

Move along the camera's own axes.

## EditCamera.slope

Half the view's height at distance 1.

## EditCamera.ray

The direction seen through a point of the view.

## EditCamera.sight

The line of sight through a point of the view: where it starts and
which way it runs. An orthographic camera's lines are parallel and start
far back, so they enter the level from outside it.

## EditCamera.pan

Slide an orthographic view by a number of screen units.

## EditCamera.zoom

Show more or less of the level in an orthographic view.

## EditCamera.project

Where a world point shows in the view, or none when it is behind the
camera.

## EditCamera.frame

Back off along the line of sight until a ball of `radius` about
`center` fits the view.

## ray_enters_box

How far along a ray it enters a box, or -1 when it misses. A ray that
starts inside enters at 0.

## axis_camera

An orthographic camera looking along an axis: "top" looks down with +y up
the screen, "front" looks along +y with +z up, "side" looks along -x with +z
up; +x or +y runs to the right.

## depth_cut

The band of depth an orthographic camera is held to, as distances along
its line of sight from its eye: [near, far], or [0, 0] when it sees every
depth. A band measured along an axis the view looks against is turned
round, as the far side of it is the nearer.

A point at depth d along the axis is (d - eye . axis) / along ahead of the eye.

## depth_of

What depth a point lies at along the axis an orthographic camera's band
is measured along.
