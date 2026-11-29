# patch

Curved patches: a grid of control points and the surface they bend.

A patch is `width` by `height` control points, both odd. Each three by three
of them is one biquadratic Bezier sheet: the surface passes through the
corner points and is pulled toward the ones between. The surface is built as
thin prisms, a pair to each small square of it, so a patch is brushes like
everything else in a scene: it draws, collides and takes materials in any
game's rules, and moving a control point builds it again.

## points_text

Control points as a field keeps them: three numbers each.

## points_from

Control points from a field, or none when it does not hold `count`.

## curve_at

A point of one quadratic curve through three control points.

## patch_surface

The surface as a grid of points: `steps` to each stretch between corner
control points. Answers (columns, rows, points row by row); no points when
the control grid is not odd by odd.

Along each of the block's three rows of control points, then across them.

## patch_brushes

The prisms of a patch: for each small square of its surface two, each a
triangle of the surface and the same triangle `thickness` behind it. A
square pinched to nothing (a cone's tip) makes none.

Where each point of the surface lies on the material, when the
control points say where they do: bent between them as the surface is.

A way out of the surface at each point: the mean of its squares'.

Its face of the surface takes the material as its three corners say.

## PATCH_KINDS

The kinds `patch_points` knows.

## patch_points

The control points of a patch of a kind, filling a box: (width, height,
points). A sheet lies flat across the top of the box; an arch spans it
along x and runs its depth; a bevel rounds one upright corner; a cylinder
and a cone stand in it; an endcap is half a pipe standing upright, open
toward the box's near side.

Five points round the far half of the box, at each of three heights.

Five points across: up one side, over the top, down the other.

Round the box by the middles of its sides, pulled toward its corners.

## points_shifted

Control points kept as a field, every one moved by `delta`.

## points_carried

Control points kept as a field, every one carried by a change of the
world that sends a point p to pivot + M (p - pivot): `across`, `along` and
`upward` are what M makes of the x, y and z axes.

## points_reversed

Control points kept as a field, each row of `width` turned end for end: a
mirrored patch laid out this way faces the way its mirror image should.

## grid_grown

A grid of control points with one more curve across it ("u": two more
columns) or up it ("v": two more rows), each carrying on from the last two
as they were going: (width, height, points).

## grid_shrunk

A grid without its last curve across ("u") or up ("v"). Unchanged when
that would leave less than one curve.

## places_text

Places on a material as a field keeps them: two numbers a control point.

## places_from

Places from a field: two numbers for each of `count` control points, or
none when the field is not that.

## places_even

Places that spread a material evenly over a patch: `wide` texels from its
first column of control points to its last, `tall` from its first row to
its last.

## places_projected_from

Places that lay a material on a patch as it lies on a plane: each control
point where the mapping puts it.

## places_slid

Places with some control points' moved: those of a row, of a column, or
all (`which` below zero).
