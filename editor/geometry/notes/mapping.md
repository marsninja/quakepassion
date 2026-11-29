# mapping

How materials lie on faces, changed: slid, scaled, turned, fitted to a
face, laid flat on it; and sides carried through a mirror, a stretch or a
turn about any axis with their materials staying where they were on them.

## side_like

A copy of a side with another material, another mapping, or both.

## mapping_slid

A mapping slid by texels.

## mapping_sized

A mapping with other scales (world units to a texel; negative mirrors).
A zero keeps the scale it had.

## spun_about

A vector turned about a unit axis by an angle in radians.

## mapping_spun

A mapping turned by degrees about the line its texture is projected
along, so one that follows the world's axes or a face goes on doing so.

## mapping_flat

A mapping that lies flat on a face: its texture plane is the face's own,
with t running down the face as nearly as the face allows.

## mapping_fitted

A mapping scaled and slid so a `width` by `height` texture covers a face's
outline `across` times one way and `down` times the other.

## mapping_carried

A mapping's axes carried through a change of the world that sends a point
p to pivot + M (p - pivot), given what M's inverse transpose makes of each
axis: the material stays where it was on the face.

## side_stretched

A side stretched about a pivot by a factor along each axis (-1 mirrors),
its material stretching with it.

## axis_vector

The unit vector along an axis: 0 is x, 1 is y, anything else z.

## side_spun

A side turned about the line through `pivot` along an axis, its material
turning with it.

## mapping_plain

A mapping as the classic one for a face: no shift, no turn, one texel a
unit.

## mapping_same

Whether two mappings lay a material the same way.

## mapping_min_fitted

A mapping scaled and slid so the texture repeats a whole number of times
across a face's outline each way, as near one texel to a unit as that
allows: the fit that distorts least.

## mapping_wrapped

A mapping carried from one face round the edge it shares with another:
turned about the line where the two planes meet, by the angle between
them, so the material runs on unbroken across the corner. None when the
planes do not meet (they are parallel).

A point on both planes, to turn about: where the hinge line passes
nearest the origin.

## mapping_bad

Whether a mapping's two axes run nearly the same way, or it has no scale:
a material laid like that is smeared into a line.

## mapping_through

How a material must lie on a plane for three points of it to have three
places on the material, in texels: none when the points are in a line, or
two of them are given one place.

The way along the plane that the material's s (then t) grows,
as long as it grows in a unit of the world.

## mapping_place

Where a point lies on a material laid by a mapping, in texels: [s, t].
