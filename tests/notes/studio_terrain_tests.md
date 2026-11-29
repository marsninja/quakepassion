# studio_terrain_tests

## test a raised corner lifts the prisms that meet at it

The middle corner belongs to six of the eight prisms.

## test a stroke raises most at its centre and nothing past its edge

Lowering never goes under the base; flattening pulls toward a height.

Smoothing brings a spike toward its neighbours; noise roughens, the same way each time.

## test heights go out as a grey image and come back

The other kind of PGM: bytes after the header.

## test erosion slumps what stands above its lowest neighbour

The peak in the middle comes down by the brush's strength; the flat round it stays.

A gentle bump comes down by half its height over its lowest neighbour, no more.

## test a rectangle of terrain is lifted, with a falloff outside it

Corners at 0, 32, 64, 96, 128 each way: those from 32 to 64 are inside.

With a falloff of 64, a corner 32 outside gets half.

Diagonally out by 32 each way is 45 away: a little under a third.

Lowering never goes under the floor.

## test cells are split along either diagonal, or each in turn

The same ground either way, to within what the diagonal of a cell with a raised corner makes of it.

The first cell is split the first way in both; the second cell differs in the alternating one.
