# studio_map_tests

A 64 cube at the origin as Quake's own editor wrote brushes.

## test a classic map reads into entities, brushes and faces

The six planes face out of the cube.

## test the Valve form carries each face's texture axes and round-trips

The rotated face's axes are written out; reading them back gives the same texels.

Writing what was read changes nothing more.

## test a Quake III map's brushDef brushes and patchDef2 patches are read

Kept row by row: the first row runs along x at y = 0, over its hump in the middle.

A block of a kind not read is counted, and what follows it still reads.
