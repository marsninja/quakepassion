# area_portal_tests

Q2 and Q3 area portals: the areas and portals of the map as a graph,
doors and relays opening them, the flood that numbers connected areas, and
what a shut portal seals off: sound, the world's faces and the models
beyond it.

## row_of_areas

Three areas in a row: 1 and 2 joined by portal 1, 2 and 3 by portal 2.

## test FloodAreaConnections numbers the areas open portals join

Every portal shut: three floods, and area 0 is not used.

Solid (area 0) is connected to nothing but itself.

CM_WriteAreaBits: the areas out of the view's flood are sealed.

From outside every area, or with culling off, nothing is.

## test a door keeps its portal open while it is not shut and relays toggle theirs

CM_LoadMap floods once, with every portal shut.

Nothing changed: no flood.

g_misc.c Use_Areaportal: each use toggles a portal no door holds.

A map without areas has no chart, and its portals still follow doors.

## two_area_level

A Q3 level of three leaves, every one in the others' PVS: leaf 0 (x > 0)
is area 0, leaves 1 and 2 (x < 0, split at y = 0) area 1. A door stands on
the plane between the areas.

## test a Q3 door between two areas is their portal, and shut it culls what lies beyond

SV_LinkEntity: the door's box reaches area 0 and, on the y > 0 side, area 1.

A monster in the far area.

Shut: R_MarkLeaves' areamask leaves only the eye's own area, and
nothing is sent from beyond the door.

From the far side the near area is the one sealed.

r_novis draws everything.

Use_BinaryMover: the portal opens as the door leaves its rest position.

The set is kept while neither the leaf nor the flood changes.

Reached_BinaryMover: shut again once it is back.

## test a relay-toggled portal is kept in saves and floods again on restore

A fresh load of the level: every portal shut.

A save from before portals were kept leaves them as the level loads.
