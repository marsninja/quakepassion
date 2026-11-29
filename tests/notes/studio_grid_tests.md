# studio_grid_tests

A floor on the grid, two boxes off it (one of them owned by a door), a
sliver that snapping would flatten, and a start standing off it.

## test a map off the grid is counted, forced on to it, and what would fall flat is left

Three brushes and one entity are off a grid of eight; the floor is on it.

Nothing is selected: the selection's snap moves nothing, the whole map's moves what it can.

The sliver two units by three would have no size on a grid of eight: it is as it was, and counted.

One step, undone as one.

On a grid of one, everything can be mended.
