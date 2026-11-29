# movement_profile_tests

## mp_mins

A standing player's box (the hulls here are expanded by it).

## mp_floor

A floor whose top is z 0, running out to x = `reach`.

## mp_standing

A player standing on the floor at `x` (eye 22 above the origin).

## test Q1 doubles its friction over a drop-off ahead

Heading back over the floor the friction is normal again.

## test Q1 air control steers at full strength toward a 30 unit wish

Turning the wish with the flight path gains speed past the run speed.

## test each game's run and crouch speeds

In the air a Q2 crouch still caps the wish; Q3 PM_AirMove does not.

## test Q1 and Q2 swimmers jump up out of the depths while Q3 ones do not

Q2 PM_CheckJump waits for the button's release; lava lifts at 50.

## mp_ladder

A floor, and a ladder face at x 32 rising to `top` in front of a ledge
whose floor is at `top`.

## test Q2 ladders climb looking up or down while pressing forward

Ground friction and the 200 limit keep the climb just under 200.

Letting go, the climber hangs on without gravity.

Crouch (upmove down) and looking down climb down.

Q1 and Q3 have no ladders: the same wall is only a wall.

## test Q2 currents carry swimmers and waders, and conveyors walkers

A wader standing on the bottom feels half the current.

## mp_brush_map

A Q2/Q3 map with one brush of `contents` spanning x -10..10.

## test Q2 brush contents mark ladders and conveyors for traces

CONTENTS_PLAYERCLIP | MONSTERCLIP | DETAIL | LADDER, as most Q2 ladders are.

Q3 reads the same bits differently: no ladder.

A window with CONTENTS_CURRENT_DOWN (city3) carries a downward conveyor.

## test Q2 water currents reach the immersion at the feet

CONTENTS_WATER | CURRENT_90 | DETAIL | TRANSLUCENT, as in cool1.

## test move commands wish each game's walk and run speeds

Q1 SV_ClientThink / Q2 PM_AirMove: the command's length, capped.

Walking diagonally goes faster than straight, up to the cap.

The jump axis only moves a swimmer.

Q3 PM_CmdScale: g_speed times the largest axis over the command's length.

A bare direction (monsters, bots) always goes at the top speed.
