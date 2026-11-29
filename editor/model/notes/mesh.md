# mesh

A model's mesh as the model editor works on it: points, triangles of
three corners each (anticlockwise seen from outside), and a place on the
skin for each point. Every tool answers a new mesh and leaves the one it was
given alone, so that a change can be kept, shown before it is kept, or
undone by going back to the mesh before it.

----------------------------------------------------------------------
What is picked

----------------------------------------------------------------------
Moving points

----------------------------------------------------------------------
Changing triangles

## Mesh.corners

Three to a triangle: indexes into `points`.

## Mesh.uvs

Two to a point, each from 0 to 1 across and down the skin; empty
when the mesh has no skin laid on it.

## Mesh.triangle

A triangle's three points.

## Mesh.normal

The way a triangle faces (of no length when it has no area).

## Mesh.bounds

The box round it: [low, high] (both the origin when it is empty).

## mesh_volume

How much a closed mesh holds: above zero when its triangles face outward.

## open_edges

How many of a mesh's edges are not shared by exactly two triangles that
run along it opposite ways: none for a closed mesh that faces one way.

## mesh_faults

What is wrong with a mesh, a line a fault: corners that point at no
point, triangles with no area, points no triangle uses, a skin that does
not match the points.

## points_of_faces

The points the chosen triangles use, each once, in order.

## faces_of_points

The triangles all of whose corners are among the chosen points.

## faces_toward

The triangles that face toward where one looks from (`front`), or away.

Edge on, a triangle faces neither way.

## ray_meets

How far along a line a triangle is met (below zero when it is not).
Either side of the triangle counts.

## face_under

The triangle a line of sight meets first (-1 when it meets none). With
`facing`, only triangles that face where the line comes from.

## point_under

The point a line of sight passes: the nearest to the eye of those within
`slack` of the line for each unit of distance along it (-1 when none is).

## mesh_moved

The chosen points moved.

## mesh_turned

The chosen points turned about an axis (0 x, 1 y, 2 z) through `pivot`.

## mesh_scaled

The chosen points stretched about `pivot`, each axis by its own factor.

## mesh_mirrored

The whole mesh mirrored across a plane square to an axis at `at`, its
triangles turned round so that they still face outward.

## mesh_flipped

The chosen triangles turned round to face the other way.

## between

A point added between two others (its place on the skin between theirs).
Answers its index.

## mesh_subdivided

The chosen triangles each cut into 2 (across the longest side), 3 (about
the middle) or 4 (through the middles of the sides). Sides shared by two
chosen triangles are cut at one new point.

Which side of a triangle is the longest is measured on `guide` when
one is given: the same cut then falls on every pose of a model.

A point in the middle, and a triangle to each side.

Turned so that the longest side is the first.

## mesh_cut

The chosen triangles cut along a plane (through `base`, across `normal`):
a triangle the plane passes through becomes three, or two when the plane
goes through one of its corners, with new points where its sides cross
the plane. Sides shared by two chosen triangles are cut at one new point.
Which sides are crossed, and how far along, is measured on `guide` when
one is given: the same cut then falls on every pose of a model.

How far each point stands off the plane; within a hair of it is on it.

Turned so that the first corner is the one alone on its side, or the one on the plane.

## mesh_extruded

The chosen triangles pushed out along the way they face, on average, by
`distance`, with walls from where they stood. With `bulk` the triangles
that were there are left in place under the new ones (bulkheads); without,
only the walls and the pushed-out triangles are left.

Each point of the chosen triangles has a twin, pushed out.

The sides of the chosen patch that no other chosen triangle shares.

A wall from the old side to the new, facing outward.

Without bulkheads a point only the old triangles used is left behind.

## mesh_pruned

The mesh without the points no triangle uses, the rest renumbered in the
order they stood in. Which points go depends only on the triangles, so
every pose of a model loses the same ones.

## mesh_welded

Points that stand in the same place made one, and the points no
triangle uses left out.

## mesh_found

What a point or a triangle of a mesh is, by its number: where the point
stands and the triangles it is a corner of; or the triangle's three points,
its area and the way it faces. Empty when there is none of that number.
