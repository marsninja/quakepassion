# blueprint

Blueprints: an original level read back as Passion builds levels, a grid
of cells 32 units across and 16 up, so its own stretches can be raised
again as prefabs.

Each cell of the grid is sampled at eight points against the level's own
BSP tree: solid, air, water, slime, lava or sky by what most of its points
are. The level's entities come with it, each brush entity with its brush
model's box.

The level is cut into regions (`Region` nodes, joined by `Cut` edges
through the doors between them) by its own level graph (its essence): the
places a body walks, jumps, rides and teleports between without passing
through a door are one region. Each open cell then goes to the region whose
places are nearest it through the air, so a room seen through a window
stays with the places that stand in it.

Only what is read from the player's own game files at run time is used;
nothing of the games is kept in the code.

## Thing

An entity of an original: its fields, its point (its origin, or the
middle of its brush model), and its brush model's box (empty for a point
entity).

## Region

A stretch of an original between its doors: its cells, its box in
cells, and what it holds.

## Cut

A door between two regions (its things' indices in the blueprint).

## Blueprint

An original level as cells: the grid (`codes`, x fastest, then y, then
z), where its first cell lies in world cells, its entities, and the region
of each cell (-1 for none).

## Blueprint.atlas

Its essence, the level graph it was cut by, and the doors (by
model) that stand between two regions.

## Blueprint.open

Whether a body can be in a cell (air or liquid).

## Blueprint.cell_of

The cell a world point lies in, [x, y, z] in the grid's own cells.

## Blueprint.region_at

The region of the open cell nearest a world point (two cells round
it at most), or -1.

## bp_code_of

A Quake leaf's contents as a blueprint code.

## bp_leaf_contents

The contents of the world at a point: down the BSP tree from the world
model's head to its leaf.

## bp_vector

A world point as a map field's three numbers.

## read_blueprint

Read an original (`game:map`, Quake's for now) from the player's files
as a blueprint: its cells, its entities, and its regions.

Eight points a cell, a quarter in from each side.

## bp_cut_door

Whether a thing is a door the level is cut at: a sliding door (not a
secret one) whose model is one of `cut` (the essence's doors that are
doorways).

## bp_doorways

The essence's doors a level is cut at: its doors that bar a doorway (not
a floor that lowers, a lift, a bridge or a secret wall).

## bp_thing_cells

The open cells a brush thing's box takes in (any part of the cell), in
the grid's cells.

## bp_root

The group a place is in (union and find over `owner`).

## split_regions

Cut a blueprint into regions by its essence: the places joined by moves
that pass no doorway (`bp_doorways`) are one region, and each open cell,
flooded from the places outward a cell a step and never through a door,
goes to the region that reaches it first. The doors between two regions are
`Cut` edges.

The places in doorways belong to no region.

Each group of places is a region, seeded at the cells its places
stand in.

The place's floor patch and the room over it, up to its roof (ten
lifts at most).

Regions too small to be a stretch (pockets, the gaps round a door)
belong to none; the rest are renumbered in order.

Each door joins the regions its cells lie beside.

The regions its cells touch, the two it touches most when more
(a room over a doorway touches it too).

Most touched first (a few at most, so sorted by hand).

A door with the same region on both sides of it (or none beside
it, then the region nearest its middle) is a door within that
region: its cells are the region's air, and it stands there as the
original's did.

## blueprint_regions

The regions of a blueprint, in order.
