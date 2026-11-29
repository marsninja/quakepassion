# door_tests

## test door opens, holds near player, waits and closes without transform drift

This point is beyond the original indexed bounds: moved hull must be found.

## test door pauses at zero time and reverses closing onto a player it cannot push

SV_Push pushes whoever is in the way; the floor pins this player.

Remove proximity activation to independently exercise obstruction protection.

## test negative wait stays open and opening cannot push a pinned player

A rising door lifts a player standing above it.

With a ceiling above, it cannot, and a negative wait keeps pushing.

## test unknown spawnflags stay static; killtarget and accel doors move

Q2 ANIMATED (16) and ANIMATED_FAST (64) only animate textures.

## test one blocked member prevents the whole door group from moving

The player under the lowering member stands on a floor.

## opens_from

Whether a closed fixture door sets off for a player standing at `origin`.

## test each game sizes a door's opening field its own way

The fixture door spans 16 x 64 x 96 units from the floor.
Q1 spawn_field: 60 sideways and 8 up and down.

Q2 Think_SpawnDoorTrigger: 60 sideways around the linked bounds, none
up or down.

Q3 Think_SpawnNewDoorTrigger: 120 through the door's thickness only.

A Q3 trapdoor is thinnest from top to bottom, and grows that way.

## test a door that starts open keeps Q1's field in place and moves Q2's and Q3's

LinkDoors sizes the field from the model's own bounds, which setorigin
to the second position leaves alone; Q2 and Q3 read the linked bounds,
88 units up with the door.

## test a door team's field is sized from the whole team

Two 64-wide halves side by side make a team 128 wide and 16 thick.
