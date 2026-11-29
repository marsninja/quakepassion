# routes

The router's view of a level graph: the flat AAS arrays the bots route
over (`engine/world/bot_routes.jac`), compiled from the graph's places and
moves, so a bot plays by the graph the proof read.

A graph read off a level's compiled navigation locates its places by a tree
built over their boxes (as the compiler builds one); a graph imported from a
level's shipped AAS file (Quake III's) keeps that file's own tree, whose
areas are its places.

## graph_aas

The AAS arrays of a graph: an area for each place (by its number), the
moves a router follows (all but the falls run to find traps) as
reachabilities, and the tree that locates the areas (the source file's,
when the graph was imported from one).

## graph_from_aas

A graph imported from a level's shipped AAS file: its areas the places,
its reachabilities the moves (all sure: the game's own compiler found
them).

## route_time

How long the way from one place to another is over a baked mesh, in
hundredths of a second as the router counts: 0 when they are in one area,
-1 when one of them is on no floor or there is no way.

## Leg

One leg of a way over the mesh: an area left at `start` and the next
arrived in at `finish`, by a travel `kind` (walked, jumped, dropped and the
games' others), taking `time` hundredths of a second.

## Descend

Walks the way a bot would take to a goal area: from the area it is set
down in, out by the passage that leaves the least time still to go, into
the area that passage enters, and on until it stands in the goal's. `times`
is the mesh's table for the goal. `lost` is set when it cannot go on.

## Descend.leave

A way never passes through more areas than there are.

## route_legs

The legs of the way from one place to another over a mesh, as the games'
bots would take it: none when they are in one area, and None when one of
them is on no floor or there is no way.

## route_corners

The corners of a way, to draw it by: where it begins, where each leg is
left and arrived at, and where it ends.

## legs_count

How many of a way's legs are of each kind: [walked, jumped up, dropped,
the games' other kinds].
