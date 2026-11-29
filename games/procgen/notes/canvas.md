# canvas

Drawing for the 2D art: shapes laid down as coverage (a field from 0 to 1,
smooth at its edges), and coverage made into pictures that look cast or cut:
raised where covered, lit from the upper left, coloured along a ramp, with
an outline and a shadow to stand off what is behind.

A stroke is a run of segments of a width; a shape is a polygon filled by
the even-odd rule, a circle, or a box. Coverage is measured at each texel's
middle from its distance to the shape's edge, which keeps edges smooth at
any size.

## segment_distance

The distance from (px, py) to the segment from (x0, y0) to (x1, y1).

## stroke

Coverage of strokes: each stroke a list of points (x, y in texels), drawn
`width` texels wide with round ends, into `into` (kept where it is more).

## polygon

Coverage of a polygon (even-odd), smoothed over its edge.

## disc

Coverage of a disc.

## box

Coverage of a box, its corners rounded by `round` texels.

## carved

Coverage taken away where `cut` covers.

## Look

How something drawn should look: its colours from shadow to highlight,
its outline's colour, and how deep it stands.

## Look.soft

How far the cast is rounded over, in texels: below zero, by the
picture's size; nothing for text, whose strokes lie close.

## cast

A picture of what `mask` covers, raised, lit, coloured by `look`, with an
outline and a drop shadow; clear where nothing is.

Rounded for its light, except a small picture, whose strokes are only
a texel or two apart and would run together.

## laid_over

`top` laid over `under` by its coverage.
