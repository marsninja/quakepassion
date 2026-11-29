# studio_q3map_tests

## crate

A box with a material that lies turned and stretched on every side, and
a side that is a ladder.

## test a brush written as Quake III's brushDef is read back with its material where it lay

A side is three points, a matrix of two rows, the material and its three numbers.

Read as if the texture were another size, the same matrix lays it at another scale.

And with no size said it is taken as 64 by 64.

## test a curved patch is written as patchDef2 with its places on the texture, and read back

The last point of the last column: a whole texture across and a whole one down.

A patch with no places of its own has the texture spread once over it; it is written in any form.

A patch whose points do not make its grid is left out.

## test a patch read into a scene is a group of prisms, and written out is a patch again

As a scene keeps it the map has the group and its prisms; for Quake III the group gives way
to the patch it stands for, in the world.

A map with no patches is the same map; a group that only looks like one is left alone.

Materials are called what a file calls them, and back.
