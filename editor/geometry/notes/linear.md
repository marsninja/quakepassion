# linear

A change of the world that keeps straight lines straight and one point
where it is: what it makes of each of the three axes says all of it. A turn,
a change of size, a mirroring and a shear are each one, and so is any of
them after another. Brushes go through one side by side, each plane and the
material on it carried along; and a box handle is read here too: what
dragging one of its nine parts to a place asks of what the box is round.

## unit

The unit vector along an axis: 0 is x, 1 is y, anything else z.

## along_axis

How far a vector reaches along an axis.

## Linear

Where the change sends the x, y and z axes.

## Linear.carry

Where a vector goes.

## Linear.volume

How many times larger a volume comes out (negative when mirrored,
nothing when the change flattens the world).

## Linear.followed

This change and then another, as one.

## Linear.slopes

What the change makes of a slope: of a plane's normal, or of an axis
a material is measured along (not yet of unit length). None when the
change flattens the world.

## Linear.back

The change that undoes this one.

## Linear.idle

Whether it changes nothing.

## linear_turn

A turn by degrees in the plane of two axes, the first toward the second.

## linear_size

A change of size by a factor along each axis (a negative one mirrors).

## linear_shear

A shear: every point slides along one axis by `amount` for each unit it
stands out along another.

## linear_text

A change as nine numbers: what it makes of x, then of y, then of z.

## linear_from

The change nine numbers say, or None when they are not nine numbers.

## point_remapped

Where a point goes when the world is changed about a pivot.

## side_remapped

A side carried through a change of the world about a pivot, its material
staying where it was on the face. None when the change flattens it.

What the pivot's own place on the material would otherwise slip by.

## sides_remapped

A brush's sides carried through a change; none when it flattens them.

## BoxDrag

What a drag of a box handle asks: a change about a pivot, and then a move.

## BoxDrag.label

What it is called when undone: Move, Turn, Stretch or Shear.

## box_part

Where a part of a box handle is, the box seen along the axis that is
neither `across` nor `up`. The parts are numbered three to a row from the
low corner: 4 is the middle, the even ones about it the corners, the odd
ones the middles of the edges.

## sound_factor

A factor a drag may size by: never nothing, and never the other way round.

## box_drag

What dragging a part of a box handle to a place asks of what the box is
round.

The middle moves it. A corner turns it about the box's middle and sizes it
alike both ways, so that the corner follows the pointer (`how` "turn": turns
only, in steps of `turn_step` degrees when that is given; "size": sizes
only, each way by its own factor, the far corner staying put). The middle
of an edge, dragged along the edge, shears: the edge slides and the far edge
stays; dragged across it, sizes that way alone (`how` "shear" or "size"
says which, whichever way the drag mostly goes).

The pointer from the box's middle, in the view's own two directions.

An edge's middle: `out` is the way out of the box through it, `run` the way the edge runs.
