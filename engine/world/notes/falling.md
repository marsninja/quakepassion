# falling

Q2 func_object (g_misc.c): a brush that falls under gravity (MOVETYPE_TOSS)
shortly after spawning, or, flagged TRIGGER_SPAWN, stays hidden and drops when
used. It lands on the first floor below its footprint and crushes whatever it
falls onto for its dmg (100 by default).

## load_falling_objects

SOLID_NOT until used: park the hidden object's hulls out of reach.

## FallingTick.floor_gap

The floor under the object's footprint: the shortest drop from its
corners and middle, ignoring its own brushes.

## FallingTick.fall

func_object_use: appear and drop.

func_object_release two frames after spawning.

## FallingTick.crush

func_object_touch: squash whatever the object came down on.
