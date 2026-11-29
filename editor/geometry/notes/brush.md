# brush

Convex brushes: the solid geometry a document is built from.

A brush is the space behind a set of planes. Each plane carries the material
and mapping of the face it makes; the face's outline (its winding) is what is
left of the plane once every other plane of the brush has cut it. This is the
arithmetic the map formats, the level view and the compiler all share; none
of it knows about the window or the engine's level format.

## BRUSH_REACH

Farther than any map reaches: the size of a plane's uncut winding.

## BRUSH_EPSILON

Points closer than this to a plane are on it.

## Plane3

A plane: the points p with normal . p = dist. A brush is behind its
planes (normal . p <= dist).

## Plane3.side

How far a point is in front of the plane.

## plane_through

The plane through three points given clockwise as seen from in front of
it (the map formats' convention), or none when they are in a line.

## Mapping

How a material lies on a face: two axes in the world that its texture's
s and t run along, each with a scale (world units to a texel) and a shift in
texels. This is the Valve 220 form; the classic form converts to it.

## Mapping.rotation

The classic form's rotation in degrees, kept so that it writes back.

## Mapping.texel

A point's texel coordinates.

## classic_axes

The classic map format's axes for a face: the texture is projected along
the world axis its normal is closest to (qbsp's TextureAxisFromPlane).

## classic_mapping

A classic mapping (shift, rotation in degrees, scale) as axes.

Turn both axes about the projection axis.

The two world axes the texture plane spans.

## Side

One face of a brush: its plane, three points on it (kept as written, so a
map reads back as it was), its material and how the material lies.

## Side.contents

Q2 and Q3: the face's content, surface flags and value.

## plane_winding

A square on a plane, big enough to be cut down to any face.

An up vector not along the normal.

## clip_winding

The part of a winding behind a plane.

The edge crosses the plane: keep where it does.

## brush_windings

The outline of each side of a brush: its plane cut by all the others.
A side the others cut away entirely has an empty outline.

## tidy_winding

A winding without the points that repeat their neighbour.

## box_sides

The six sides of a box.

## windings_bounds

The box around a set of windings: [low, high], or none when empty.

## brush_holds

Whether a point is inside (or on) a brush.

## ray_enters_brush

How far along a ray it enters a brush, with the side it enters by, or
(-1, -1) when it misses. The ray starts outside.

## winding_area

The area of a winding.

## brush_volume

A brush's volume: the pyramids from a point inside to each face.

## side_on

A copy of a side with another plane (its points go: they were the old
plane's).

## clip_sides

Cut a brush in two along a plane: the part behind it and the part in
front, each closed with a new side that takes `material` (or the material of
the brush's first side). A part the plane leaves nothing of is empty.

## turned_z

A vector turned about the vertical axis by an angle in radians.

## settled

A component within a rounding error of a whole number, made whole: a
quarter turn leaves a box's planes exactly on its axes.

## side_turned

A side turned about the vertical line through `pivot`, its material
turning with it.

A point of the old plane, carried round the pivot.

What the pivot's own texel would otherwise slip by.

## cylinder_sides

An upright prism with `count` sides inscribed in a box: a cylinder when
there are many.

The wall through two neighbouring points of the ellipse.

## wedge_sides

A ramp filling a box: full height along its far side (+y), nothing along
its near one.
