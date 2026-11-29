# aas

Quake 3 Area Awareness System files (maps/*.aas): the areas, reachabilities
and point-location tree the original bots navigate with (botlib be_aas_file.c,
version 5 with its XOR-scrambled header).

## TRAVEL_INVALID

botlib aasfile.h travel types.

## TFL_INVALID

be_aas.h travel flags: which travel types and area contents a route may use.

## TFL_DEFAULT

be_aas.h TFL_DEFAULT: everything but rocket, BFG and weapon-assisted jumps,
the grapple, lava, slime and do-not-enter areas.

## AREACONTENTS_WATER

aasfile.h area contents.

## PRESENCE_NORMAL

aasfile.h presence types: which of the player's boxes fits in an area.

## AREA_GROUNDED

aasfile.h area flags.

## travel_flag_for_type

be_aas_route.c AAS_TravelFlagForType: the travel flag a travel type needs.

## area_contents_travel_flags

be_aas_route.c AAS_GetAreaContentsTravelFlags: entering an area also
needs the flag of its liquid (or air) and of do-not-enter contents.

## area_mover_model

The BSP model of the mover an area lies in (AREACONTENTS_MOVER with its
AREACONTENTS_MODELNUM, bspc 2.1 and later), or 0.

## AasReach

A reachability. `face_num` and `edge_num` (facenum, edgenum) carry what the travel type needs
besides its two points: for elevators and bobbing platforms `face_num & 0xFFFF`
is the mover's BSP model, and a bobbing platform's `face_num >> 16` holds its
spawnflags and `edge_num` the axis positions of its two ends (be_aas_reach.c).

## Aas.area_at

be_aas_sample.c AAS_PointAreaNum: descend the node tree; negative children
are areas and zero is solid.

## Aas.trace_areas

be_aas_sample.c AAS_TraceAreas: the areas a line passes through, in
order from `start`, each with the point where the line enters it; at
most `limit` of them.

The far side waits while the near side is walked first.

## Aas.box_areas

be_aas_sample.c AAS_BBoxAreas: the areas a box touches, at most
`limit` of them.

AAS_BoxOnPlaneSide2: the box's corners nearest and furthest
along the plane's normal.

## header_i32

A header integer. Version 5 files hide their header: be_aas_file.c
AAS_DData XORs each byte after the version with its offset times 119.
Version 4 (AASVERSION_OLD, e.g. q3dm19) stores it plainly.

## aas_bytes

A navigation's data as an arena's file: Quake III's AAS (version 5, its
header hidden as be_aas_file.c hides it), with the lumps a router reads:
the tree's planes and nodes, the areas with their settings, and the ways
between them. The others (faces, edges, portals, clusters) are empty.

be_aas_file.c AAS_DData: each header byte after the version XORed with its offset times 119.
