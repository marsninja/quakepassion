# navigation

Bounded ground routes using the same hull and steps as actor movement.

Routes are transient hints. Moving geometry is checked again when following them.
No point-visibility edge is assumed to be walkable.

## waypoint_reached

Whether a walker at `origin` has reached a route waypoint: within 8 units,
or `loose`ly within 12 units horizontally and 28 vertically (a step or a
landing away).

## walk_edge

Coordinates are hull origins, not eye positions. Sample support throughout an
edge so a clear ray across a pit does not become a navigation connection.

## WalkProbe

A probe yields after one 12-unit movement sample. Searches never perform a
complete multi-edge collision search in a single simulation tick.

## NavigationPoint

The level owns this learned connectivity graph. Exact endpoints and hull
stance form the cache key; different floors and clearances cannot alias.

## NavigationGraph.remember

Mover bounds include their complete travel. Never cache a connection
touching one: its support can change every tick without invalidating
unrelated static navigation or scanning the whole cache.

Keep level memory bounded even during long sessions.

## NavigationGraph.refresh

Graph links are derived hints; rebuild links as connections are
requested again. Preserve unaffected collision results.

Bounds cover complete mover travel. A walk can climb
multiple steps; include the maximum probe step rise.

## JumpProbe

Arena jump links use the same gravity and swept hull as actor movement.
One flight sample is charged to the global navigation budget.

## RouteSearch.advance

One call performs at most one collision sample. Graph bookkeeping is
bounded by the same search expansion limit as the synchronous API.

Mark the attempt so a failed flight is not retried indefinitely.

Preserve the takeoff point as an explicit path action.

## ground_route

Synchronous convenience for offline validation only. Live actors use RouteQueue.
