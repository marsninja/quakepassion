# thick

Lines of more than one thickness, for a renderer that draws them one
pixel wide: a thick line is that line again, a little to either side of
itself as the view sees it.

## WIDEST_LINE

The widest a line is drawn.

## thick_shifts

How far to either side of itself, in pixels, a line of `width` pixels is
drawn again: none for one pixel, and half a pixel apart so that a screen
with two of its own pixels to each of ours shows no gaps.

## line_across

The way across a line as a view sees it: of length one, in the plane of
the view's `right` and `up`, and square to the line there. A line that runs
straight at the view has every way across it, so the view's right.

## pixel_reach

How much of the world one pixel covers at a point `ahead` of the eye, in
a view `tall` pixels high: `span` world units fit an orthographic view's
height, and one in perspective opens `fov` degrees from top to bottom.
