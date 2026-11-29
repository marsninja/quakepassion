# arena

The dev arena: two graybox rooms joined by a doorway, built by hand into
the world graph. This file is the contract for what phase 2's BSP loader
must produce — areas, portals, and a player, wired with connect operators.

Function bodies live in impl/arena.impl.jac.

Implementations for the dev arena: the box helper and the hand-built two-room
graph. Declarations live in arena.jac.

## build_arena

Room A: x 0..256 | Room B: x 256..512 | both y 0..256, z 0..128.
Doorway in the shared wall: y 96..160, z 0..96. Each room owns its complete
shell (shared wall duplicated on both sides) so culling one room never
leaves holes in the other.

floor

ceiling

west wall

south wall

north wall

east wall, south of door

east wall, north of door

lintel over door

a crate to fly around

floor

ceiling

east wall

south wall

north wall

west wall, south of door

west wall, north of door

lintel over door

pillar

pillar
