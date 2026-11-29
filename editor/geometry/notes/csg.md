# csg

Brushes cut by brushes: what is left of one outside another, what two
share, a shell of walls, two joined into one, and the brush around a set of
corners. Every result is convex brushes again, so each tool's output is
something every other tool takes.

## CSG_SLIVER

Brushes smaller than this hold nothing worth keeping.

## same_plane

Whether two planes are the same plane facing the same way.

## pruned_sides

A brush without the sides the others cut away entirely, and without a
side that repeats an earlier one.

## common_sides

What two brushes share: one brush, or no sides when they only touch or
are apart.

## axial

Whether a plane faces straight along an axis.

## carve_sides

What is left of `target` outside `cutter`, as convex pieces: none of them
when the cutter swallows it. Answers None when the two do not overlap, so
the target is left as it was. The cut faces take the target's material, or
the cutter's sides' when `lined`.

The cutter's sides that face along an axis cut first: a slanted side's
plane reaches far beyond the cutter, and cutting by it early would split
the target a long way from the hole.

## hollow_sides

A brush as a shell of walls `thickness` deep: the brush with its inside
carved out. No pieces when the walls would meet in the middle.

## on_grid

A coordinate within a rounding error of a whole number, made whole.

## brush_corners

Every corner of a brush, once. A corner a rounding error off the unit
grid is put on it, so brushes built from corners stay exact.

## merged_sides

Two brushes as one, when together they are convex (a wall cut in two put
back): the sides of both that neither pokes through. No sides otherwise.

## nearest_side

The side of `like` that faces most nearly the way `normal` does.

## hull_sides

The brush around a set of corners (their convex hull). Each side takes
its material from the side of `like` that faces most nearly its way, and
that side's mapping too when the two are the same plane turned a little.
No sides when the corners lie flat.

Every corner is on this plane: nothing is enclosed.

## corners_moved

A brush with the corners nearest `spots` moved by `delta`: the brush
around its corners afterwards. No sides when that would be flat.

## brush_edges

The edges of a brush, each once, as pairs of corners.

## joined_pieces

Convex pieces with every pair that together is convex joined: fewer
brushes filling the same space.
