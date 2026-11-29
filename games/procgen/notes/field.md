# field

Fields: a picture of numbers, one a texel, that every generated texture is
built from. A field wraps at its edges, so a texture made from fields tiles:
noise is drawn on a lattice that repeats across the field, blurs and slopes
read across the edge from the other side, and patterns are laid out in
whole repeats.

Every field here is made from a seed by arithmetic alone, so the same seed
makes the same field every time, natively and interpreted.

## Field.at

The value at (x, y), wrapping.

## Field.sample

The value between texels, read smoothly, wrapping.

## flat

A field of one value.

## lattice

A number from 0 to 1 for a lattice point, the same every time for the same
seed and point.

## value_noise

Value noise over `cx` by `cy` lattice cells that repeat across the field,
from 0 to 1.

## fbm

Fractal noise: `octaves` layers of value noise, each with twice the cells
of the one before and `keep` of its weight, from 0 to 1.

## Cells

Cellular noise: `count` points scattered across the field, and for each
texel the distance to the nearest (`near`) and to the next nearest
(`next`), in texels, wrapping; `cell` numbers the nearest point.

## Courses

Bricks in `rows` courses of `cols`, every other course set over by half a
brick: `height` is 1 on a brick's face falling to 0 in the mortar over
`mortar` texels; `brick` numbers each texel's brick (-1 in the mortar).

## panels

Panels: a grid of `nx` by `ny` plates, each raised over a bevel `bevel`
texels wide with a seam `seam` texels wide between them. Like bricks, but
square on and with every course in line.

## rivets

Round bumps on a grid of `nx` by `ny`, each `radius` texels across, rising
to 1 at their middles; inset from the grid's corners by `inset` of a
cell.

## stripes

Stripes across the field: `count` of them along x (`across` False: along
y), a smooth wave from 0 to 1.

## warp

Each texel moved by the two fields `dx` and `dy` (each from 0 to 1, read
about their middle) times `amount` texels.

## blur

The field softened: each texel the mean of the square `radius` texels
about it, wrapping (two passes, one each way).

## shade

Light on a height field from above and to the left, as the games' artists
lit their textures: 0.5 where the field is level, more on slopes facing the
light, less on those facing away. `depth` is how steep a step of 1 is.

The light comes from up and to the left, a little above the surface.

## creases

Where the field bends inward: high in the creases between raised parts,
where dirt gathers.

## normalized

The field stretched to run from 0 to 1.

## levels

The field's values from `low` to `high` stretched to 0 to 1, clamped.

## combine

Two fields mixed: `mode` add, multiply, max, min, screen, or mix (by
`amount`).

## streaks

Long thin marks along one direction (scratches, grain, streaks of rust
running down): noise stretched `stretch` times along y.

## lattice3

A number from 0 to 1 for a point of a three-dimensional lattice.

## noise3

Value noise in three dimensions, from 0 to 1: what a sky is painted from,
read along the direction each texel of the sky box looks, so the box's sides
meet without a seam.

## fbm3

Fractal noise in three dimensions, from 0 to 1.
