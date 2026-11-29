# q2walls_parts

What breaks the big floors of the Quake II base, depot, warehouse and
prison stretches into the rooms their originals have, drawn in a prefab's own
cells through its `Raising`: walls across a floor with a raised sill in each
opening, humps across an aisle, rows of small side rooms standing a step over
the floor, and an end's way out into a yard under the sky.

## spaced_boulders

Boulders against the walls of a floor (the box x0..x1, y0..y1 on lift `z`):
`count` lumps of rock a cell or two across and two to five lifts high, each
touching the box's edge, clear of `clear` and of the box's corners, and two
cells from each other, so no pocket is left between them to fall into.

## partition

A wall across a floor on lift `z`: the box x0..x1, y0..y1 (a cell thick
one way) up to lift `top`, with openings (`gaps`, [a, b] each along the wall's
length) `high` lifts tall over a sill a lift high, so the floor either side of
it is a floor of its own and a body steps over.

## side_rooms

A row of `count` side rooms each `width` cells along by `deep` cells in,
standing a step over the floor on lift `z`, cut from a block of solid: along x
from `x` when `along_x`, else along y from `y`. (`x`, `y`) is the block's
corner; the rooms open the way `out` goes (+1 or -1 across the row) through a
wall a cell thick, each opening three cells wide. Answers each room's middle
[x, y], on lift z + 1.

## gate_yard

An end's way in out of doors: a hall from the near wall to the cell line
`wall`, its way in cut, and a pair of doors through `wall` into a yard under
the sky (from `wall` to the far wall, lifts `low` to `tall`), the door `panels`
panels two cells wide each, all wanting `key` when one is given. Answers the
yard.
