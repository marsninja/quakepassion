# secret_door_tests

## test secret doors step clear by the brush's full extent, not its stored bounds

qbsp stores submodel bounds a unit inside the brush; Mod_LoadSubmodels
spreads them back out, so fd_secret_use moves the whole 16 x 64 brush.

## test explosions open shootable secret doors in sight but not named or shielded ones

Beyond the blast's reach, T_RadiusDamage deals no points.

CanDamage: a wall between the blast and the door's middle shields it.

## test a Q2 secret door shoots open the way city3's does and fires no targets

city3: ALWAYS_SHOOT | 1ST_LEFT, wait 5, no targetname.

1ST_LEFT: the first move is to the left of the arrow.

Shot again while open, it stays its course (takedamage is off until
door_secret_done).

## test Q2 secret door flags and wait are Q2's own

Flag 1 is ALWAYS_SHOOT, not Q1's OPEN_ONCE: a targeted door is shot
open with it and left to its target without it.

A wait of -1 holds the door open for good (door_secret_move3).
