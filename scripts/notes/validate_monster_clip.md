# validate_monster_clip

Q2 clip brushes on the original maps: inside a monster clip brush a
monster's box is in solid and the player's is not, and inside a player clip
brush the other way round (MASK_MONSTERSOLID against MASK_PLAYERSOLID). The
two views share every other hull, so a point where they differ lies in a
clip brush that names only one of them.

    jac build scripts/validate_monster_clip.jac --native -o .jac/validate_monster_clip
    QP_MAPS=base1,train DYLD_LIBRARY_PATH=vendor .jac/validate_monster_clip

## clip_shown

How many of `hulls` have a point, on a 3 by 3 by 3 grid through their
bounds, where `stopped` starts in solid and `passing` does not.

## with entry

The world's own clip brushes; those of plats, doors and walls
that come and go ride with their movers and are only counted.

A clip brush sunk in other solid shows nothing either way; over the
maps there are plenty of each kind standing in the open.
