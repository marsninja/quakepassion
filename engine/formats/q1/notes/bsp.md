# bsp

Quake 1 BSP decoding: BSP29, and BSP2, the same file with the 16-bit counts
and indices of its faces, edges, leaves, nodes and clip nodes widened to 32
bits (and leaf and node bounds to floats) for maps past BSP29's limits. Disk
indices remain explicit until graph assembly.

## single

A number rounded to single precision, as a C float holds it.

## bsp29_child

A BSP29 node's or clip node's child: an unsigned 16-bit number, an index
below `count` and otherwise a leaf (nodes) or contents (clip nodes) counted
down from 65535, as QuakeSpasm's Mod_LoadNodes_S and Mod_LoadClipnodes read
them so a map may hold more than 32767. Within that many it is the signed
number Quake read.

## is_q1_bsp

Whether a file is a Quake 1 map this parser reads.

## parse_bsp

BSP2 widens these records; everything else is BSP29's.

Quake's text is bytes: its high half is the conchars' bronze letters.

dface_t, or dface2_t: plane, side, first edge, edge count, texinfo,
four styles, light offset.

Textures named '*' are liquids: water, slime, lava and teleporters.
Mod_LoadFaces: sky and liquid ('*') surfaces are SURF_DRAWTILED.

CalcSurfaceExtents keeps each coordinate in a float: the sum is
rounded to single precision before the extents are taken. The
light compilers did the same, so a face's lightmap is the size
they wrote only with that rounding; without it a coordinate a
hair past a 16-unit line adds a texel the lump does not hold.

dleaf_t, or dleaf2_t with float bounds and 32-bit mark ranges.

ambient_level[4]: water, sky, slime, lava.

Standalone brush assets can contain a zero offset with no VIS lump.
There is no visibility stream to address; expose all leaves instead.

dnode_t firstface and numfaces: the faces on this node's plane.

Hull 2: the 64x64x88 box of shamblers, ogres and fiends.
