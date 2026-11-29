# kept

What a bake added to a compiled level, kept apart from the level. A level
is compiled afresh every time it is loaded, since a game played in it
writes on it; its light and its cells take far longer than the compiling
does, and are the same whenever the scene is. Kept under a mark of what the
level was built of, they are given to a level compiled from the same thing
again in place of being worked out again.

## KeptBake.face_count

What the level must still measure for these to fit it.

## KeptBake.lit_samples

Light: each face's lightmap size and place, where its corners lie
in it, and the colours of the corners of what moves.

## KeptBake.light_styles

Each face's light styles, the grid for models, and what the light
bake said of itself.

## KeptBake.vis

Cells: the planes that cut the plan, the branches, each cell's
box and faces, and the rows of what sees what.

## KeptBake.leaf_marks

A bake by planes: each leaf's contents, cluster and area, the
areas' portals, and the outlines of the leaves and portals.

## keep_bake

Take from a level just baked what the bake gave it. `plane_base` and
`warned` are how many planes and warnings it had when only compiled.

## give_bake

Give a level only compiled the light and cells kept from one built of the
same thing. False, with the level untouched, when they do not fit it.

The area portals numbered as the bake numbered them.
