# movement

Shared fixed-step walking behavior over the collision query interface,
played by each game's own movement rules (MovementProfile).

## unstick

Q1 SV_CheckStuck: a body embedded in the floor or a wall by a unit or two
(Q1 e2m7's start is; a player pressed onto a mover's clip plane) is moved up
to 17 units up and one unit sideways to the first free spot, as the
original does for a stuck player each frame.

## MovementProfile

One game's player movement rules, chosen once for a level: Q1's
SV_ClientThink (sv_user.c) and SV_WalkMove (sv_phys.c) with QuakeC's
PlayerJump and CheckWaterJump, Q2's Pmove (qcommon/pmove.c) and Q3's
PmoveSingle (game/bg_pmove.c). The defaults are the walk monsters and bots
move by (movement_profile("")).

## MovementProfile.max_speed

The standing top speed (sv_maxspeed, pm_maxspeed, g_speed) and gravity
(sv_gravity, pm->s.gravity, ps->gravity).

## MovementProfile.friction

Ground friction takes `friction` times max(speed, stop_speed) a second
(sv_friction/sv_stopspeed, pm_friction/pm_stopspeed). Q1
SV_UserFriction multiplies it by sv_edgefriction when the ground ahead
drops away; Q1 and Q3 (PM_Friction while walking) measure the speed
along the ground, Q2 in full.

## MovementProfile.water_friction

Water friction takes speed * water_friction a second: Q2/Q3
pm_waterfriction times the waterlevel, wading too; Q1 SV_WaterMove
rubs sv_friction off a swimmer only.

## MovementProfile.accelerate

Acceleration on the ground and in the air (sv_accelerate,
pm_accelerate, pm_airaccelerate). Q1 SV_AirAccelerate caps the wished
speed at 30 but pushes with the whole wish, the air control bunny
hopping and air strafing live on; Q2's pm_airaccelerate 0 falls back to
PM_Accelerate at 1, as Q3's pm_airaccelerate is.

## MovementProfile.knockback_skid

Q3 PMF_TIME_KNOCKBACK: a knocked-back body skids, with no ground
friction, air acceleration and gravity on the ground (PM_WalkMove).

## MovementProfile.can_duck

Crouching (Q2 and Q3 PM_CheckDuck): the hull's lowered top and eye, the
speed cap (pm_duckspeed; Q3 g_speed * pm_duckScale, walking only) and
whether ducking needs the ground (Q2). Q1 has no crouch.

## MovementProfile.wade_slowdown

Q3 PM_WalkMove slows a wader to 1 - (1 - pm_swimScale) * waterlevel / 3
of its speed.

## MovementProfile.swim_scale

Swimming: the wish speed is max speed times `swim_scale` (Q1
SV_WaterMove 0.7, Q2 PM_WaterMove 0.5, both scaling the -60 sinking
drift too; Q3 caps the wish at speed * pm_swimScale), gained at
`swim_accelerate` (sv_accelerate, pm_wateraccelerate). Q1 adds only
what the swimmer's whole speed lacks. Q1 and Q2 swim with the
stair-stepping move, Q3 slides.

## MovementProfile.swim_jump

Jumping in the water lifts a swimmer at 100 (80 in slime, 50 in lava):
Q1 PlayerJump, and Q2 PM_CheckJump, which waits for the button's
release, the landing hold and a sink slower than 300.

## MovementProfile.kickoff_speed

The ground: rising faster than `kickoff_speed` off its plane leaves it
(Q2 PM_CatagorizePosition 180, Q3 PM_GroundTrace 10). Jumps go up 270:
Q1 PlayerJump adds it, Q2 PM_CheckJump adds and keeps at least 270, Q3
sets it. Q2/Q3 jump before friction (strafe jumping keeps speed); Q2
PMF_TIME_LAND holds off a jump after a hard landing. Q1/Q2 walks keep
to the floor over a ramp's crest where Q3 kicks off.

## MovementProfile.air_step

Stairs: Q2/Q3 PM_StepSlideMove steps in the air too, Q1 SV_WalkMove
only in the water; Q3 never steps up while rising clear of the ground.
Q1 takes any step that lands on a floor and rubs speed off against a
wall the view faces (SV_WallFriction).

## MovementProfile.water_jump_low

Water jumps: waist deep, solid `reach` ahead at `low` and open at
`high` springs the swimmer out at `lift` with `push` forward. Q1
CheckWaterJump pushes into the wall and SV_WaterJump holds it until
clear of the water, without gravity or stair steps; Q3
PM_CheckWaterJump pushes along the view, Q2 level with it.

## MovementProfile.climbs_ladders

Q2 ladders (PM_CheckSpecialMovement, PM_AddCurrents, PM_AirMove): climb
at 200, drift at most 25 a side, no gravity.

## MovementProfile.current_speed

Q2 currents (PM_AddCurrents): pm_waterspeed in the water (half for a
wader on the ground), 100 on a conveyor floor.

## MovementProfile.flight_friction

Q3 flight (PM_FlyMove): pm_flightfriction and pm_flyaccelerate.

## MovementProfile.scaled_command

How a move command sets the wished speed. Q1 SV_ClientThink and Q2
PM_AirMove take the length of forward*fmove + right*smove (walking at
cl_forwardspeed, running at twice it, a diagonal faster until the cap);
Q3 PM_CmdScale gives the top speed times the command's largest axis.

## MovementProfile.command_speed

The speed a move command wishes for, capped at `top`: `forward`,
`side` and `up` are its axes in fractions of a full (run speed) command
worth `full` units a second, and `vertical` says whether the up axis
moves the body too (swimming) or only enters Q3's scale (walking). A
`full` of 0 marks a bare direction (monsters and bots), which always
goes at `top`.

PM_CmdScale: speed * max(|axis|) / |command|, the up axis
(a held jump) always counted.

## movement_profile

The movement rules `game` plays by; "" is the monster and bot walk.

## Motion

Where a move ends and how fast; `stepped` is how far it climbed a step
(Q3 PM_StepSlideMove's delta, the height of its EV_STEP_* event), `wall`
the upright wall a stair-stepping move ran along (Q1 SV_FlyMove's blocked
step trace).

## step_slide

A slide that climbs a stair of up to 18 units when that goes further.
Grounded bodies always may; `air_step` lets an airborne one catch a ledge
(Q2/Q3 PM_StepSlideMove), `rise_needs_ground` refuses a rising one with no
floor a step below (Q3), and `prefer_step` takes any step landing on a floor
(Q1 SV_WalkMove).

A step cannot improve an unobstructed horizontal move (including rest).

Q3: "never step up when you still have up velocity", unless a floor
lies within a step below; walking up a ramp still climbs a stair at
its top.

Q1's downmove also carries the tick's fall (SV_Physics_Client adds
gravity on the ground too), so it finds a floor level with the start;
the ground probe's quarter unit stands in for it.

## MovePlayer

One fixed step of a body's own movement: flight, a water jump, swimming,
climbing a ladder or walking, as its profile's game moves (Q1 SV_ClientThink
and SV_Physics_Client, Q2 Pmove, Q3 PmoveSingle). `wish` is the level
walking direction and `swim_wish` the view-relative one; `command` is the
move command they came from (x side, y forward, z the jump/crouch axis, Q2
cmd.upmove) in fractions of a full command worth `command_full` units a
second (Intent.move; a `command_full` of 0 moves a bare direction at full
speed, as monsters and bots do), and `current` the water current at the
feet (Immersion.current).

## MovePlayer.integrate

Q1 SV_CheckStuck before the move: a body left inside solid (on a
mover's clip plane) is put on the nearest free spot.

Q2 Pmove drops pm_time each move; PMF_TIME_LAND ends with it.

Q1 FL_JUMPRELEASED, Q2/Q3 PMF_JUMP_HELD clear with the button up.

Q3 PmoveSingle: flight comes before water jumps and swimming.

Q2 PM_CheckSpecialMovement waits out pm_time before looking for a
ladder or a water jump.

A swimmer at a Q2 ladder only takes its ground friction.

## MovePlayer.walk

Walking, falling and climbing (Q1 SV_AirMove, Q2 PM_AirMove, Q3
PM_WalkMove/PM_AirMove) with the ground check and jump before them.

Only rising off the ground (a jump or a kick) leaves it, measured
away from the plane so walking up a ramp stays on it.

A climber keeps its height (Q2 only records the ground entity).

The speed the body hit the ground at (Q1 jump_flag, Q2
oldvelocity, Q3 PM_CrashLand's previous velocity).

Q2 PM_CatagorizePosition: landing faster than 200 units a
second holds off the next jump for 18 (over 400: 25)
pm_time units of 8 ms.

Q2 PM_CheckJump refuses while PMF_TIME_LAND is set.

Q2/Q3 pmove check the jump before friction, so a jump on landing
keeps its speed (strafe jumping); Q1 SV_ClientThink rubs and
accelerates before PlayerPreThink's PlayerJump.

Q2/Q3 PM_ClipVelocity against the ground both ways: the walk
follows the slope down a ramp instead of hopping off it.

Q1 SV_AirMove drops a backward forwardmove while teleport_time
runs, so nobody backs straight into the teleporter they left.

Q2 PM_AddCurrents: water currents at the feet, conveyor floors.

Q2 PM_AirMove on a ladder: no gravity; with no climb wished the
vertical speed settles by gravity's worth each second.

Q2 PM_AirMove keeps a walker's vertical speed through the push
(a current's lift included); Q3 skids under gravity.

The view eases up the step (ViewFeedback.step) rather than jumping.

## MovePlayer.swim

Q1 SV_WaterMove, Q2 PM_WaterMove, Q3 PM_WaterMove: view-relative
swimming, sinking at 60 with no input, without gravity.

Q1 PlayerJump / Q2 PM_CheckJump: "swimming, not jumping".

Q1 measures what is lacking against the whole speed.

## MovePlayer.fly

Q3 bg_pmove.c PM_FlyMove: view-relative thrust at pm_flyaccelerate,
slowed by pm_flightfriction on top of any water's.

## MovePlayer.apply_friction

Q1 SV_UserFriction/SV_WaterMove, Q2 and Q3 PM_Friction: the ground's
friction (doubled at a Q1 drop-off, none for a Q3 skid, a ladder's in
Q2), the water's, and flight's, taken off the speed together.

Q2/Q3 PM_Friction: stop sliding, still free to sink.

## MovePlayer.at_edge

Q1 SV_UserFriction: the leading edge is over a drop-off when nothing
lies within 34 units below the feet 16 units ahead.

## MovePlayer.accelerate

PM_Accelerate / SV_Accelerate: gain up to accel * wish_speed a second
along `direction` toward `wish_speed`; Q1 SV_AirAccelerate aims only at
`cap` of it.

## MovePlayer.on_ladder

Q2 PM_CheckSpecialMovement: a ladder brush within a unit of the body,
level with the view's heading.

## MovePlayer.ladder_wish

Q2 PM_AddCurrents on a ladder: pressing forward while looking 15
degrees up or down climbs, as jump and crouch do; sideways drift is
held to 25 a side. A body already moving faster vertically than the
climb keeps its wish.

## MovePlayer.rub_wall

Q1 SV_WallFriction: a stepping move along a wall the view faces
keeps only (1 + facing + 0.5) of its speed, down to half head on.

## MovePlayer.follow_ground

Q2 PM_StepSlideMove traces a walk back down onto the floor, so the
body stays on the ground over the crest of a ramp or onto a slope below
rather than lifting off it for a hop. Only the gap a walkable slope can
open over this move is closed; ledges and stairs are still fallen from.
The velocity follows the floor it lands on, as the ramp's climb would
otherwise carry on past the crest.

Floors are walkable up to 0.7 (about 45.6 degrees): tan = 1.02.

## MovePlayer.take_off

Q1 PlayerJump / Q2 PM_CheckJump / Q3 PM_CheckJump: 270 units a second
up (Q1 added to the vertical speed, Q2 added but at least 270), and not
again until the button is released (FL_JUMPRELEASED, PMF_JUMP_HELD).

## MovePlayer.check_water_jump

Q1 CheckWaterJump, Q2 PM_CheckSpecialMovement, Q3 PM_CheckWaterJump:
waist deep, facing a wall that is solid at the waist and open above it,
the swimmer springs out of the water.

## MovePlayer.water_jump_move

Out of the water without control: Q1 SV_WaterJump holds the push until
the body leaves the water, with no gravity while wet and no stair steps;
Q2/Q3 fall under gravity and give control back once falling.

Q1 keeps pressing toward the ledge (movedir) until clear of the water.

## SetStance

Crouching and standing (Q2/Q3 PM_CheckDuck): the hull's top drops and the
eye lowers while crouched, standing again only where there is room. The
body's top speed is its game's standing one; MovePlayer caps a crouch.
