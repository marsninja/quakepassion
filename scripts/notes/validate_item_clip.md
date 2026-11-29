# validate_item_clip

Items over clip brushes on the original maps. Q2 droptofloor and Q3
FinishSpawningItem put an item down with MASK_SOLID, which no clip brush
stops, so an item whose box stands in player clip is kept and can be picked
up (every item of q3dm19 sits over a thin clip brush). For each map: how
many items the level keeps, how many of them were placed inside a clip
brush, and that the player collects one of those by walking onto it.

    jac build scripts/validate_item_clip.jac --native -o .jac/validate_item_clip
    QP_MAPS=q3:q3dm19,q2:city3 DYLD_LIBRARY_PATH=vendor .jac/validate_item_clip

## with entry

The item entities placed where a player's mask is in solid and
MASK_SOLID is not: inside a clip brush.

One of them, where it was put down, is there to be taken.

Standing on the floor the item lies on.
