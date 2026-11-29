# map_areas

The areas a Quake II or Quake III map is cut into, and what closed area
portals seal off (Q2 cmodel.c, Q3 cm_test.c: FloodAreaConnections,
FloodArea_r, CM_AreasConnected, CM_WriteAreaBits).

Every leaf of the map lies `Within` one `MapArea` (dleaf_t area; the `Area`
nodes of the level graph are the leaves themselves). Areas meet only at area
portals: an area `Joins` each `AreaPortal` on its border, and the portal's
`open` flag says whether the two sides are connected now. Doors and relays
open and close the portals (engine/world/area_portals.jac).

Whenever a portal changes, `FloodAreaConnections` numbers the areas again:
areas that reach each other through open portals share a flood number.
Sound, sight for the renderer and the entities sent to the view all ask the
same thing of it: whether two areas carry the same number.

## AreaMap

The level's areas, in index order, and the view's side of them.
`first` is the lowest area the map uses: Q2 leaves area 0 unused (solid
leaves carry it), Q3 numbers from 0 and marks solid leaves -1.

## AreaMap.floodvalid

floodvalid, and a count of the floods run (what was built from
one is stale once it moves on).

## AreaMap.view_flood

The flood number of the area the frame is drawn from
(CM_WriteAreaBits' area), -1 while nothing is sealed off.

## AreaMap.area

The area of this index, or None for a leaf outside every area.

## AreaMap.connected

CM_AreasConnected: whether open portals join two areas. Q2's unused
area 0 (solid) is connected to itself alone, Q3's -1 to nothing.

## AreaMap.look

CM_WriteAreaBits for a frame drawn from area `index`: every area out
of its flood is `sealed`. With `culling` off (r_novis), or from outside
every area, nothing is.

## MapArea

One area (carea_t): its flood number, valid while `floodvalid` is the
map's, and whether closed portals hide it from the current view.

## Within

A leaf lies within its area (dleaf_t area).

## AreaPortal

One area portal. In Q2 it is a func_areaportal entity, `style` being its
number in the map's portal table (dareaportal_t portalnum), and `toggled`
Use_Areaportal's count; a portal number no entity carries stays shut. In
Q3 it is a door standing between two areas (SV_AdjustAreaPortalState).
`activation` takes a relay's use.

## Joins

An area borders a portal (dareaportal_t: the far side `Joins` it too).

## FloodArea

FloodArea_r: carry a flood number from an area through every open
portal on its border to the areas beyond.

## FloodAreaConnections

FloodAreaConnections: every flood so far is void; each area not yet
reached starts a new one.

## FloodAreaConnections.renumber

The view is drawn from a flood number that no longer means anything.

## AreaProbe

SV_LinkEntity's areas for a box: the areas of the leaves it reaches, in
the order met. The level supplies CM_BoxLeafnums through its BSP graph
(`touching`, abstract so it dispatches to the level module's
implementation).

## area_map_of

The level's area map (None for a level without areas).
