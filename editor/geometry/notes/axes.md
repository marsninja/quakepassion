# axes

The three ways a handle may run: the world's, a thing's own, or as the
view sees. A thing's own are a brush's from its sides, or an entity's from
the way it faces; they are given in the order of the world's they lie
nearest, so a thing that has not been turned has the world's own.

## world_axes

The world's three, in order.

## ordered_axes

Three at right angles, each put where the world's axis it lies nearest
is, and turned to point the way that one does.

## brush_axes

A brush's own axes: the way its first side faces, the way of the side
most nearly square to that, and the third square to both. The world's when
the brush has no two sides to tell by.

Made square to the first, whatever the brush's own slant.

## facing_axes

An entity's own axes from the way it faces, in degrees round the
upright: ahead, to its left, and up.

## kept_to_axis

A move kept to one axis: as far as it goes along the axis, in whole
steps of `step`.
