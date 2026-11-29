# sculpt

Sculpted models: shapes as signed distances, joined smoothly and made a
mesh.

A model is sculpted from `Prim` nodes, each a solid with a place and turn
of its own (an ellipsoid, a tapered capsule, a rounded box, a capped
cylinder, a ring), a material, how softly it melts into what it touches
(`blend`), how lumpy its skin is (`bumps`) and whether it cuts away instead
of adding (`carve`). Their distances are joined by a smooth minimum, so a
shoulder runs into an arm and a barrel into its housing the way modelled
ones do, not as separate tubes.

The solid is made a mesh by surface nets: a grid over its bounds, a point
in every cell the surface passes through (where the surface crosses the
cell's edges, on average), and a face across every grid edge the surface
crosses. The grid is made coarser until the mesh fits the budget a model
format allows. Each point keeps its material (the solid nearest it), a
place on its material's tile (projected along the surface's facing), and
the two solids nearest it with how much each holds it, so a skinned model
can carry each point with the bones its solids ride on.

## Prim

A solid of a sculpture, placed at rest: `at` its middle (a capsule's
first end), `to` a capsule's other end, `x`, `y`, `z` its axes; `size` its
radii (an ellipsoid), half lengths (a box), radius and half length (a
cylinder, along z) or ring and tube radius (a ring about z); `r1`, `r2` a
capsule's radii at its ends; `round` a box's or cylinder's rounding; and
`owner` the bone (or part) it rides on.

## Prim.bound

Its box, grown by its blend and bumps (outside it, it adds nothing).

## Prim.distance

How far `p` is from its surface (below zero inside).

An ellipsoid (Inigo Quilez's bound).

## turned_axes

Axes turned by roll (about x), pitch (about y) and yaw (about z),
degrees, from `x`, `y`, `z`.

## smooth_min

The smooth minimum of two distances: `k` how wide the fillet between
them is.

## SculptMesh

What a sculpture comes to as a mesh: points, triangles (three point
numbers each), each point's material, its place on its material's tile
(s, t from 0 to 1), its facing, and the two solids that hold it most with
their shares.

## Sculpture

A sculpture: its solids, and the grid it is sampled on.

## Sculpture.distance

How far `p` is from the whole (below zero inside).

## Sculpture.facing

The facing of the surface at `p` (the distance's gradient).

## Sculpture.mesh

The sculpture as a mesh of at most `budget` points, sampled
`cells` cells along its longest side (fewer when that is too many).

Nothing thinner than most of a cell, or the net loses it (a
blade, a dog's leg broken into pieces).

## Sculpture.thicken

Every solid at least `least` thick (radius, half length) every way.

## Sculpture.nets

Surface nets over the box `lo`..`hi`, `count` cells along its longest
side.

The distance at every grid corner.

A face across each grid edge the surface crosses, joining the four
cells round it.

## Sculpture.face

The quad across the grid edge from corner (i, j, k) along `axis` (0 x,
1 y, 2 z), if the surface crosses it, wound to face outward.

## Sculpture.dress

Each point's facing, material, tile place and holders; triangles
turned to face out where the grid's winding was wrong.

Each holder's share falls off with how much farther it is.

A place on the tile, projected along its strongest facing.
