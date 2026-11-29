# touchup

Fine work on a terrain: which corners of its grid go together, which of
its cells do, and where the edge of such a group runs.

A terrain's heights stand at the corners of its grid, (cols + 1) by
(rows + 1) of them, row by row; its cells are numbered row by row too.
Corners "go together" when they are joined corner to corner along the grid
and stand within a variance of the height of the one first picked: a
terrace, a floor, the top of a ridge. Cells go together the same way, by the
mean height of their four corners.

## corner_near

The corner of the grid nearest a place: [col, row].

## cell_at

The cell a place is in: [col, row], or [-1, -1] off the terrain.

## kin_corners

The corners that go with one: joined to it along the grid, each within
`variance` of its height. The corner itself is the first.

## cell_level

The mean height of a cell's four corners.

## kin_cells

The cells that go with one: joined to it side to side, each with a mean
height within `variance` of its own. The cell itself is the first.

## cells_corners

The corners of a set of cells, each once, in order.

## corners_lifted

Heights with some corners moved up or down, none below the base.

## cells_outline

The edge of a set of cells, as lines along the terrain's own surface:
every side of a cell in the set that no other cell of the set shares. For
drawing round the group before something is done to it.

Each side: the neighbour across it, and the two corners it runs between.
