# exits

Map-defined campaign exit requests, separate from application loading.

## ExitTick.check

Q1 changelevel_touch: SUB_UseTargets before the level changes.

## exit_cinematic

The film a request plays first (sv_init.c SV_Map: "name.cin+next" plays
video/name.cin, then goes on to the rest as the next server).

## exit_map

Keep the unit marker and spawnpoint in the request; only the asset name is normalized.

## load_exits

Load the level's exits; the trigger collision map their volumes are cut
from, whose hull graphs the level's teardown destroys (Level.triggers).

Q2 use_target_changelevel ignores the exit's own target, killtarget,
delay and spawnflags; Q1 changelevel_touch fires its targets itself.

Q1 NO_INTERMISSION (1) goes straight to the next map.
