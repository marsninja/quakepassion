# primitive

Quake III's own way of laying a material on a brush's side: "brush
primitives". A side keeps a matrix of two rows of three numbers. The two
ways the texture runs across the face are measured against two axes that
follow from the face's normal alone, and the matrix says how far along the
texture, in whole repeats of it, a step along each axis goes, and where it
starts. A material here lies by two axes of the world, a scale and a shift
in texels (as Valve's form has it); these turn one into the other, given
the texture's size.

## primitive_base

The two axes Quake III's tools measure a face's texture along, from the
face's normal (their ComputeAxisBase): the first lies level, the second
runs down the face.

## mapping_of_primitive

How a material lies, from a side's matrix (six numbers, a row after a
row) and the texture's size. A matrix that lays the texture flat along a
line is no way to lie: the material then lies as on a new brush.

## primitive_of_mapping

A side's matrix, from how its material lies and the texture's size: the
same texel at every point of the face. An axis that leans out of the face
counts only by what lies in it; what it adds at the face's own distance
goes into the shift.

## primitive_place

Where a point of a face lies on its texture by the face's matrix, in
whole repeats: what Quake III's compiler works out.
