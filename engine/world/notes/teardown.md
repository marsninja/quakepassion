# teardown

Level teardown. A live edge keeps both of its nodes alive, so a level's
graph outlives the level unless it is destroyed: loading the next level
tears the last one down.

## Teardown

Gathers every node reachable from where it starts, and from its extra
roots, over edges in either direction.

## destroy_graph

Destroy `start`'s graph and everything connected to `roots`; the number
of nodes destroyed.

## level_roots

The node graphs a level owns besides its world's: its BSP areas and
splits (the leaves of its brush models' trees among them, which no edge
joins to the world), its collision map's and its trigger collision maps'
(Level.triggers).

## collision_roots

The node graphs a collision map owns: its hull trees and bounds tree.
