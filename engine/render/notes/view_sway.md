# view_sway

How moving the body sways the view and the gun, per game: the view bob,
the strafe roll and running pitch, and where the first-person weapon sits
and points.

Q1 view.c V_CalcRefdef: V_CalcBob (cl_bob 0.02, cl_bobcycle 0.6, cl_bobup
0.5) lifts the eye and the gun and pushes the gun forward, V_CalcRoll
(cl_rollangle 2, cl_rollspeed 200) rolls the view, and CalcGunAngle turns the
gun with the view but neither its roll nor the weapon punch. Q2 p_view.c
ClientEndServerFrame (bobmove, bobtime), SV_CalcViewOffset (run_pitch 0.002,
run_roll 0.005, bob_up 0.005, bob_pitch 0.002, bob_roll 0.002) and
SV_CalcGunOffset (bob and turn lag on gunangles), computed each 100 ms server
frame and lerped between them by the client. Q3 bg_pmove.c PM_Footsteps
(bobCycle), cg_view.c CG_OffsetFirstPersonView (cg_runpitch 0.002, cg_runroll
0.005, cg_bobup 0.005, cg_bobpitch 0.002, cg_bobroll 0.002) and cg_weapons.c
CG_CalculateWeaponPosition (bob, landing drop and idle drift).

Profiles keep per-tick state (the bob cycles, the Q2 server frame) that
`tick` advances as each physics tick begins, having kept the tick-start value
so a frame between ticks blends the two like the bodies around it.

## ViewPlacement

Where the eye and the gun are this frame and how each is turned, in
radians and the engine's sense (positive pitch looks up).

## ViewBase

The view before the body's sway: the eye after steps and landings, the
aim, the damage and fall kick (Quake degrees, positive pitch looks down) and
the weapon punch (degrees, positive looks up), and the landing dip.

## ViewBase.barred

Quake's status bar covers the bottom of the view; false when its
HUD leaves the whole view clear.

## up_radians

Degrees (Quake's sense) to radians in the engine's pitch sense.

## quake_pitch

The engine's pitch sense (radians, positive up) in Quake degrees.

## ViewSway

Passion's view: no sway; the gun sits at the eye and turns with it.

## ViewSway.reset

A new level: every cycle starts over.

## ViewSway.recoil

The player fired: Q2's kick_origin and random kick_angles, pushing
the view `back` units against the aim, shaking it up to `shake` units on
each axis and turning it up to `twist` degrees ([pitch, yaw, roll]).

## ViewSway.tick

A physics tick begins: keep what the frames between this tick and the
next blend from, then follow the body as the last tick left it. `moving`
is whether the player is trying to move.

## ViewSway.landed

The body landed (Q3 PM_CrashLand starts the footstep cycle over).

## ViewSway.place

Place the view `share` of the way through the last tick, at
`clock` seconds of simulation time.

## q1_view_bob

Q1 V_CalcBob: the bob rises over the first cl_bobup of each cl_bobcycle
and falls over the rest, 0.3 of it steady and 0.7 swinging, in proportion to
the flat speed, held between -7 and 4 units.

## q1_view_roll

Q1 V_CalcRoll: degrees of roll for strafing, reaching cl_rollangle at
cl_rollspeed.

## Q1ViewSway.place

V_CalcRefdef: the eye rises by the bob and rolls with a strafe; the
gun rises by the bob and moves forward by 0.4 of it, pointing along the
aim with the damage kick's pitch but neither roll nor punch (CalcGunAngle,
before the punch). Under the status bar it sits 2 units higher, the
viewsize 100 fudge that keeps it clear of the bar; with the whole view
clear (viewsize 120) there is none.

## Q2ViewFrame

Q2's view and gun offsets for one server frame (SV_CalcViewOffset's bob
and velocity angles, SV_CalcGunOffset's gunangles), in Quake degrees.

## Q2ViewSway

Q2 runs the view offsets in the game each 100 ms server frame and the
client lerps between the last two (CL_CalcViewValues): bobtime advances by
bobmove (1/16, 1/8 or 1/4 by speed) each frame on the ground, keeps its
rate in the air and starts over below 5 units a second; the gun lags a
turn by a fifth of the last frame's change. A shot's kick_origin and
kick_angles last the server frame it was fired in (ClientEndServerFrame
clears them), so the view pushes out and back over two frames.

## Q2ViewSway.crandom

crandom(): a cosmetic stream, not the game's.

## Q2ViewSway.server_frame

ClientEndServerFrame: this frame's bob and the offsets from it.

SV_CalcViewOffset: velocity and bob angles, and the bob height.

SV_CalcGunOffset: gun angles from bobbing, inverted on odd cycles,
then from the view's change since the last frame.

This frame's weapon kick, then cleared.

## Q2ViewSway.place

CL_CalcViewValues: the eye and angles lerped between the last two
frames' offsets; the gun at the eye, turned with the view (kicks and
all) plus its own gunangles (CL_AddViewWeapon).

How far the frame shown is through the server frame in progress.

## Q3ViewSway

Q3 PM_Footsteps: bobCycle runs 256 units a stride, 0.4 a millisecond
running (0.5 crouched), only on the ground and only while trying to move,
starting over once the body stops.

## Q3ViewSway.place

CG_OffsetFirstPersonView and CG_CalculateWeaponPosition.

Velocity angles, then the bob, visible even at low speeds.

The gun: bob angles (inverted on odd strides), a quarter of the
landing dip more, and the idle drift.

## view_sway_for

The sway profile for a game.
