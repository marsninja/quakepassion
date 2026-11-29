# pickup_tests

## test pickup sweeps include fast crossings and the shorter crouch hull

Q2 boxes: the item 15 each way and the player's, each a unit bigger.

Crouched (a 28-unit shorter box) the player no longer reaches up to an
item 40 units above its origin.

## test each game touches an item where its own boxes meet

Q1 health and ammo reach from their origin to '32 32 56', widened 15
across (FL_ITEM): touched from 64 to one side and only 32 to the other.

Keys and artifacts reach from '-16 -16 -24'.

Q3 BG_PlayerTouchesItem: 44 ahead and 50 behind across x, 36 otherwise.

The whole tick goes by the item's own box: a Q1 player 60 units off to
the far side of a health box takes it, 40 units before it does not.
