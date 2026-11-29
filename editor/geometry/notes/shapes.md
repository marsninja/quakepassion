# shapes

Shapes built of brushes: each fills a box and comes back as convex
brushes, one or many. A cone and a ball are one brush; stairs, an arch and a
pipe are several.

## tidy

Every corner of a shape, a rounding error off the grid put on it.

## shell

The brush round a set of corners, every side in one material.

## cone_brushes

A cone standing in a box, its tip over the middle: a pyramid when it has
four sides.

A pyramid's corners are the box's; a cone's go round its ellipse.

## ball_brushes

A ball filling a box (`dome`: its upper half, standing on the box's
floor), with `count` sides round it.

## stair_brushes

Straight stairs rising toward +y: `steps` blocks, each a step higher and
a step further, every one standing on the floor.

## spiral_brushes

Stairs winding once round the middle of a box: each step a wedge of the
circle, a step higher than the last.

## ring_brushes

A ring of `count` blocks between two ellipses `thickness` apart, in the
plane of two axes and as deep as the box along the third: `sweep` of a turn
of it, from `start`.

Upright: the ring lies in x/y and is as tall as the box. Otherwise it
stands in x/z, as deep as the box along y, from the box's floor.

## arch_brushes

An arch spanning a box along x and as deep as it along y: a half ring of
`count` blocks, `thickness` through.

## pipe_brushes

An upright pipe filling a box: a ring of `count` blocks, `thickness`
through, open down the middle.

## bicone_brushes

Two cones base to base in a box: one brush, a point above and below.

## torus_brushes

A ring lying in a box (a torus): `count` blocks round it, each the brush
between two slices of the tube, the tube `thickness` across.

Eight points round the tube's slice at this turn.

## xtree_brushes

Thin walls crossed at the middle of a box, as a tree or a bush is faked:
`count` of them, each two units through.

## fan_brushes

A fan of wedges from a line to an arc, standing in x/z and as deep as
the box along y: `sweep` of a circle, from `start`, about `hub`.

## cap_brushes

A cap: the half disc an arch leaves open, filled, in `count` wedges.

## corner_brushes

A rounded corner: a quarter disc standing in the box's low corner, in
`count` wedges (one wedge is a bevel).

## column_brushes

A column: a shaft of `count` sides between a foot and a head as wide as
the box, each an eighth of its height.

## landing_brushes

Stairs that turn back on themselves: up the left half of the box to a
landing across its far end, and back up the right half.

The landing takes the far quarter of the box, at half its height.

The second flight comes back toward the near end, from the landing up.

## caulked

Brushes with the faces another of them covers given a material that is
not drawn: what is inside a shape of several brushes costs nothing.

Covered: another brush has a side facing this one in the
same plane, and holds every corner of this face.

## level_fan_brushes

A fan filling a box: `count` wedges round the middle, each a brush of its
own from the middle out to the rim, the full height of the box. Together
they are a round floor or a drum cut like a cake, each slice to be raised,
lowered or given a material of its own.

## SHAPE_KINDS

The kinds `shape_brushes` knows.
