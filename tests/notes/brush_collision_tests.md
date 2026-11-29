# brush_collision_tests

## test clip brushes stop only the masks that name them

CONTENTS_SOLID 1, CONTENTS_WINDOW 2, CONTENTS_PLAYERCLIP 65536,
CONTENTS_MONSTERCLIP 131072. Each row: the contents, then whether Q2's
MASK_PLAYERSOLID, MASK_MONSTERSOLID and MASK_SOLID stop at them.

A monster's own box keeps the mask, and a shot (MASK_SHOT) stops
only at what is solid.

Q3 has no monster mask: its player clip stops every body, and nothing
that traces with MASK_SOLID (an item put down by FinishSpawningItem).
