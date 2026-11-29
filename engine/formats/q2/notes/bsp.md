# bsp

Quake II BSP38 and WAL decoding.

## worldspawn_fields

A map's worldspawn fields, read without parsing the rest of it.

## parse_q2

nexttexinfo chains animated textures (-1 ends the chain).

q_shared.h SURF_WARP (8), SURF_TRANS33 (16), SURF_TRANS66 (32) and
SURF_FLOWING (64).

Mod_LoadFaces: SURF_SKY (4) and SURF_WARP (8) surfaces take
SURF_DRAWSKY and SURF_DRAWTURB and have no lightmap.

dbrushside_t texinfo is a signed short; bevels have none.

dnode_t firstface and numfaces: the faces on this node's plane.

darea_t (numareaportals, firstareaportal) and dareaportal_t (portalnum,
otherarea): each area's portals to its neighbours (CMod_LoadAreas).
