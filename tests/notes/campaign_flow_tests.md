# campaign_flow_tests

Campaign level flow: activation chains that skip unsupported targets, exits
with their own targets, Q2 elevators, monster teleporters and pushes, removable
walls, and the messages and sounds of doors and keys.

## test chains skip targets without a use and keep firing the rest

A second recipient of the trigger's target has no use here.

## test Q2 changelevels with targets, delays and flags still load

use_target_changelevel ignores the exit's own delay.

## test monsters use named Q1 teleporters just after their use and die on the player

A second monster arriving on the player's spot explodes itself.

## test a fast monster crossing a thin teleporter between ticks still uses it

A leap carries it from one side of the 16-unit trigger to the other.

Placed far away (a respawn or another teleport) is not a sweep.

## test door touch messages, key wording and mover sounds follow the originals

The moving loop runs while the door travels and the stop plays at rest.

## test Q3 doors and buttons sound as they set off, turn back and arrive

Use_BinaryMover turning a moving door back plays its start sound again.
