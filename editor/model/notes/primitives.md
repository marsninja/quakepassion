# primitives

Meshes made from nothing, each filling a box: a ball, a dome, a cone, a
double cone, a cylinder, a flat fan and a ring. Every one is closed and
faces outward, but the fan, which is one sheet seen from above.

## PRIMITIVE_KINDS

The kinds there are.

## ring

A ring of `count` points round an ellipse in a box, at a height, drawn in
by `share` (1 for the box's own width). Answers the first point's index.

## single

A point of its own (a pole, the middle of a cap). Answers its index.

## band

Triangles between two rings of `count` points, the first the lower.

## cap

Triangles from a ring to one point: above it (`up`), or below.

## primitive_mesh

A mesh of a kind filling a box. `count` is how many sides it has round
it; `tube` how many round a ring's own thickness. An empty mesh for a kind
there is not.

Rings from the bottom (or the middle, for a dome) up to the pole.
