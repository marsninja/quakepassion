# shapes

Meshes built from shapes: boxes, tubes, cones, balls, rings, turned
profiles and extruded outlines, each laid on its own tile of the skin, so a
model's skin can paint each piece with a material of its own.

A `Shaper` gathers pieces into one mesh: points, triangles (anticlockwise
seen from outside, as the model editor keeps them) and a place on the skin
for each point. Each piece is placed by a frame: its middle, and the
directions its own x, y and z run along.

## Frame

Where a piece stands: its middle and its three axes (unit length).

## frame_along

A frame at `at` whose z runs from `at` toward `toward`.

## Tile

Which tile of the skin a piece is laid on, as the part of the skin's
width and height its corner and size take.

## Tile.uv

A margin keeps a piece from reading its neighbour's texels.

## grid_tile

The tile of `index` in a skin cut into a grid of `columns` by `rows`.

## Shaper.quad

Four points as two triangles, anticlockwise a, b, c, d.

## Shaper.box

A box `size` (whole lengths) about the frame's middle.

Each side: its outward axis and the two that run across it.

## Shaper.lathe

A turned shape: a profile of (radius, height) pairs from the bottom up,
turned about the frame's z in `segments` steps; capped at either end
whose radius is not nothing.

## Shaper.tube

A tube from the frame's middle along its z for `length`, from radius
`r0` to `r1`.

## Shaper.ball

A ball of radii `radii` about the frame's middle; `bumps` (a function's
stand-in: a list of offsets by ring and segment) roughens it.

## Shaper.ring

A ring (a torus) about the frame's z: `major` its radius, `minor` its
thickness.

## Shaper.slab

An outline (x, y pairs, anticlockwise) extruded `depth` along the
frame's z, about its middle.

The faces as fans (the outlines are kept convex enough for that).
