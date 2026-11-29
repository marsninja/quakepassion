# lighting_tests

## test a linear lamp falls off as Quake's did, half of it whatever the angle

100 units under it, square on: (300 - 100) of 255, which doubles on screen.

Half as far left to reach: half the light, and it reaches no farther.

Struck at 60 degrees, three quarters of it.

## test Q3 models take the light grid, shifted for overbright, around walls

A 2x2x2 lattice over a 64x64x128 cell: the lower four points lit, the
upper four inside walls (black).

Ambient 20, directed 40 (red only), light from straight above
(longitude 0).

R_ColorShiftLightingBytes: four times brighter, whole colours scaled back.

Ambient 80 scaled by 0.6 plus the minimum 32; the wall points are
left out rather than darkening the blend.

Lit from above: a face turned up takes the directed light, one turned
down only the ambient.

A lump that does not fit the lattice leaves models without the grid.
