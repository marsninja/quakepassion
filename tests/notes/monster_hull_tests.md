# monster_hull_tests

Monsters move with their own box: Q2 brush hulls shift their planes for
the monster's mins/maxs, and Q1 maps give wide monsters hull 2.

## gap_room

A floor at z 0 and two walls leaving an 80-unit gap across x, expanded
by the player's box as the Q2 loader does.

## test a boss's own box stands on the floor and cannot pass a narrow gap

Q2 bosses have their origin at their feet (mins z 0).

The player-sized soldier fits through the 80-unit gap; the boss does not.

A monster away from its own game's maps keeps the player's box.

## test a boss walking into a gap stops at its own edge

The wall's face is at y -16; the boss's front is 64 ahead of its
origin, so its tenth 12 unit step is its last.
