# secret_doors

Q1 and Q2 two-stage secret doors built on the shared translating mover
graph: a door steps aside, waits a second, slides back along its arrow, holds,
and returns the same way (Q1 doors.qc fd_secret_use to fd_secret_done, Q2
g_func.c door_secret_use to door_secret_done).

## load_secret_doors

Mod_LoadSubmodels spreads a brush model's stored bounds by a unit on
each side, so `size` is the brush's full extent: the door steps
clear of its opening instead of leaving a two-unit sliver in it.

Only Q1 lets the map override the two distances.

The door stays open for good with Q1's OPEN_ONCE (1) or Q2's wait
of -1 (door_secret_move3). Q2's flag 1 is ALWAYS_SHOOT instead, and
Q1's NO_SHOOT (8) and YES_SHOOT (16) are bits Q2 does not read.

Q1 secret_touch prints any message; Q2 gives door_touch only to a
targeted door with one.

Q1 func_door_secret: `sounds` 0 means 3. SP_func_door_secret indexes
Q2's door sounds but nothing in door_secret_* plays them.
