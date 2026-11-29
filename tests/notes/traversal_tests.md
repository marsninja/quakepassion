# traversal_tests

## teleported

A player sent through a `game` teleporter to a spot in the open air.

## test Q1 keeps a teleported player from backing up for 0.7 seconds

teleport_touch sets teleport_time; SV_AirMove drops a backward
forwardmove until it runs out, and leaves the strafe alone.

Forward is never held back.

## test Q3 holds a teleported player's exit speed for 160 ms

TeleportPlayer: pm_time 160 with PMF_TIME_KNOCKBACK. Q2 holds the
player in place instead, and neither sets Q1's teleport_time.

## test a Q3 teleport shows CG_SpawnEffect in place of a spray

EV_PLAYER_TELEPORT_IN at a player's origin: the effect model 24 units
below it, a local entity fading over half a second.

TeleportPlayer leaves one where the player was as well.

Other games keep their own flashes and leave no effect entity.
