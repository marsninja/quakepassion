# speaker_tests

## test authored speaker flags paths and toggle state survive saves

Q3 plays sexed sounds on the activator; Q2 at the speaker.

## test target_speaker keys follow each game's SP_target_speaker

Q2 loops are always volume 1 at the looping falloff; -1 is everywhere.

Q3 ignores volume and attenuation, and repeats speakers with a random.

CG_Speaker tests s.clientNum (random in tenths): 0.05 never repeats.

## test each game's spatialization falls off at its own rate

Quake: attenuation / 1000 a unit from the source.

Quake II: full inside 80 units, loops at 0.003, ATTN_NORM at 0.0005.

Quake III: 0.0008 a unit past 80, whatever the attenuation.

## test teleporters hum as triggers.qc and g_misc.c make them

The same rule draws the pad and its sparkle.
