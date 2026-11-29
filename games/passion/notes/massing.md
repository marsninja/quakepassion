# massing

The massing: the level as a grid of cells, each solid or the air of one
space (a room or a corridor), 32 units across and 16 up.

Spaces and corridors carve air into it, and may put solid back (balcony
slabs, pillars, stairs). What stands is turned into brushes by keeping only
the solid that touches air (a shell a cell thick, diagonals included, so the
world is sealed) and merging it greedily into boxes. Each shell cell belongs
to the space whose air it touches, and a box holds cells of one space only,
so each brush can take its materials from the space it faces.

## CellBox

A box of cells, `low` inclusive and `high` exclusive, with the space it
belongs to.

## CellBox.low

Its low corner in world units.

## CellBox.high

Its high corner in world units.

## Massing

The grid. `owner` holds for each cell 0 (solid) or the number of the
space whose air it is (space id + 1).

## Massing.carve

Make a box of cells the air of space `space` (an id, or -1 to make it
solid again). Air is clipped a cell inside the grid, so the shell always
has room for its wall; solid is clipped to the grid.

## Massing.fill

Solid again (a slab, a pillar, a step).

## Massing.solid_box

Whether a box of cells is all solid (nothing carved there yet).

## Massing.facing

The space a solid cell faces: the owner of the air beside it (sides
first, then above and below, then the diagonals), or 0 when it touches
no air.

## Massing.shell

The solid that touches air, merged into boxes, each of one space.

## Massing.headroom

How many cells of air are open straight above a cell (headroom in
cells), counting from the cell itself.

## Massing.standing

Whether a cell is floor to stand on: air with solid under it.

## cell_floor

A cell's middle in world units, standing on its floor.

## floor_reached

Floor reachable from a cell by walking: standing cells with room for a
body (four lifts), joined to their four neighbours when those are at most a
lift higher (a step) or any height lower (a drop). Answers the reached
cells' indices.

Extra ways (teleporters): from one cell to another, [x0, y0, z0, x1, y1, z1].

Level, or down until a floor (only through air).

## shell_steps

`Massing.shell` a step at a time: it pauses every few layers of the
massing, and puts the boxes in `boxes`.

Every solid cell beside air (diagonals too) is shell: grown out from
the air, the solid a face away taking that air's space first.

Each shell cell's key: its space and which of its six sides face
air, so a box holds only cells alike on every side and each side
of a box faces air all over or not at all.

Grow along x, then y, then z while every cell matches.
