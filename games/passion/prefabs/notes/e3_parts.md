# e3_parts

Builders the modules of Quake's third episode share, for floors the way its
levels break them: walls across a hall with an arch and a sill, floors sunk
in terraces, the beds of flooded ways.

- `cross_wall`, `long_wall`: a partition across a hall, its arch's sill a step
  high, so the two sides are two floors.
- `sunken`: a part of a floor sunk in terraces a step high each, walked in and
  out of anywhere.
- `flooded_way`: a passage under a walkway, full of liquid to the slab's
  underside, swum from one pool to the next.
- `ridged_bed`: the bed of a flooded way in bands a step apart.

## cross_wall

A wall along y at cell x from y0 to y1, standing on lift z up to `top`, an
arch `wide` cells across at y `at`, `high` lifts tall over a sill `sill` lifts
high.

## long_wall

A wall along x at cell y from x0 to x1, standing on lift z up to `top`, an
arch `wide` cells across at x `at`, `high` lifts tall over a sill `sill` lifts
high.

## sunken

The box x0..x1, y0..y1 of the floor on lift z sunk `tiers` lifts, a lift a
terrace and a cell in from the last, so a body steps down and up anywhere.
What stands on the floor there (a pillar, a stair, a lift) would be left
hanging: keep the box clear of them.

## flooded_way

A passage of the box x0..x1, y0..y1 from lift `bottom` up to lift `top`,
full of liquid `code` to its roof: joined to pools either side whose surface
stands at `top`, a body swims from one to the other under the floor over it.

## ridged_bed

The bed of a flooded way (the box x0..x1, y0..y1 on lift `bottom`) in bands
`every` cells long along x, every other one a lift higher: what is under the
surface is several floors, as an old cistern's is.
