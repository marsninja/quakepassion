# terrain

Terrain: a grid of heights built as brushes.

A terrain is `cols` by `rows` cells, each `cell` units square, with a height
at every corner of the grid. Each cell is built as two prisms, split along
one diagonal, standing on a flat base: two because four corners at four
heights do not lie in one plane, and each prism's top does. Sculpting
changes the heights; the brushes are then built again from them, always in
the same order, so a cell's brushes keep their place.

## heights_text

Heights as a field keeps them: whole numbers where they are whole.

## heights_from

Heights from a field: (cols + 1) by (rows + 1) of them, or none when the
field does not hold that many numbers.

## flat_heights

A flat terrain's heights.

## terrain_brushes

The brushes of a terrain whose low corner is at `origin` (its z is the
underside of the base): two for each cell, row by row. A corner's height is
measured up from `origin.z + base`, and is never let below the base's top.
`like` gives, brush for brush, the sides to take materials from.

Split along the diagonal from the cell's low corner to its far
one; or along the other; or one and then the other, cell by
cell, so ridges run either way.

Built again, a prism keeps the materials it had been given.

## sculpted

Heights after a stroke of a sculpting brush centred at (x, y) in the
world, `radius` wide, falling off smoothly to its edge. `how` is "raise"
(by `amount` at the centre; negative lowers), "flatten" (toward `amount`),
"smooth" (toward the mean of each corner's neighbours, `amount` of the way)
or "noise" (a fixed roughness of up to `amount`).

One at the centre, none at the edge, level at both.

What stands above its lowest neighbour slumps toward it.

The same roughness for the same corner, every time.

## lifted

Heights with every corner inside a rectangle of the world lifted by
`amount` (lowered, when it is negative), and those within `falloff` of the
rectangle by less the farther they are from it.

How far outside the rectangle the corner is.

## heights_image

Heights as a plain grey image (a PGM, the text kind): a row of the image
a row of corners, north at the top, the tallest corner white.

## image_heights

Heights from a grey image of either PGM kind, white being `tallest`
units up: (columns, rows, heights), or none when it is not such an image.

Three numbers after the mark: width, height and the brightest value.

The image's top row is the terrain's far one.

## falloff_of

How far outside a rectangle a lift falls away to nothing, from a word: so
many units, or with a `%` after it that share of the rectangle's shorter
side. Nothing, and what is no number, is no falloff.
