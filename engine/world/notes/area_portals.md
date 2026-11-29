# area_portals

Area portals as the games open and close them.

Quake II (g_func.c door_use_areaportals, g_misc.c Use_Areaportal,
cmodel.c CM_SetAreaPortalState): a func_areaportal entity carries a portal
number of the map's table. A door opens the portals it targets while it
stands open, and a relay toggles one.

A level the studio bakes takes Quake II's: its bake numbers each
func_areaportal (`style`) and lists the two areas it stands between.

Quake III (g_mover.c Use_BinaryMover and Reached_BinaryMover, sv_game.c
SV_AdjustAreaPortalState): a door whose box reaches two areas is the portal
between them, open from the moment it leaves its rest position until it is
back.

The areas, the flood that numbers them and what it seals off are in
engine/world/map_areas.jac.

## OpensPortal

A door and the portal it opens (door_use_areaportals,
SV_AdjustAreaPortalState); `start_open` doors (DOOR_START_OPEN) stand open
at rest.

## chart_areas

CMod_LoadAreas and CMod_LoadLeafs' areas as a graph: a `MapArea` for
each area of the map, every leaf `Within` its own. None for a game or map
without areas. A studio's baked level numbers its areas as Quake II does,
from 1 (its solid leaves are in area 0).

## load_area_portals

The level's portals and the doors that hold them, then the first flood
(CM_LoadMap ends with FloodAreaConnections, every portal shut).

## load_entity_portals

Q2 SP_func_areaportal: each entity is a portal that starts shut; the
areas listing its number (dareaportal_t) border it.

## load_door_portals

Q3 SV_LinkEntity and SV_AdjustAreaPortalState: a door part whose box
(its model's, a unit wider each way) reaches two areas is the portal
between them, held by its team's leader.

areanum and areanum2: the first area met and the last other one.

## AreaPortalTick

Once per tick: relays toggle their portals, and a door keeps the portals
it holds open whenever it is not at rest. A portal that changed floods the
areas again (CM_SetAreaPortalState, CM_AdjustAreaPortalState).

## open_portals

The portal numbers open now.
