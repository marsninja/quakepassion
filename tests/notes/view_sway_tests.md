# view_sway_tests

Each game's view bob, strafe roll and first-person gun placement (Q1
V_CalcBob/V_CalcRoll/V_CalcRefdef, Q2 SV_CalcViewOffset/SV_CalcGunOffset,
Q3 CG_OffsetFirstPersonView/CG_CalculateWeaponPosition).

## test Q1 bobs with the flat speed over a 0.6 second cycle, between -7 and 4

A quarter through the cycle the swing peaks: 6.4 at 320 is held at 4.

Three quarters through, it is at its lowest.

## test Q1 lifts the eye and gun by the bob and pushes the gun forward

The view takes the kick, the strafe roll and the punch; the gun only
the kick's pitch.

## test Q2 bobs per 100 ms server frame and draws between the last two

Two server frames: bobtime 0.25 then 0.5 (bobmove 1/4 above 210).

run_pitch and bob_pitch look down while running forward.

Halfway to the next frame, halfway between.

Standing still starts the cycle over.

## test the Q2 gun lags a turn by a fifth of the last frame's change

The frame after the turn: yaw -2 and roll -1 degrees against it.

A frame later the gun has caught up.

## test Q3 bobs on the stride cycle, only on the ground and while moving

Between ticks the cycle is drawn between its tick values.

Airborne, or not trying to move, the cycle holds; stopped, it restarts.

## test the Q3 gun drifts idly, drops a quarter more on landing, and bobs

CG_CalculateWeaponPosition idle drift: (xyspeed + 40) * sin(time) / 100.

## test the view places the eye from the body, or shows the dead view

Q3 shows its dead from outside (CG_OffsetThirdPersonView): 40 behind
the body's eye and 8 above it, looking over it toward the killer.

Q2's dead view is from the eye of the body where it lies, with no dip,
rolled over and looking up at the killer.

Q1 rolls the player's own view over.

Q2's fall kick also lowers the eye by 0.4 of it as it fades.

## test Q3's death camera is CG_OffsetThirdPersonView, worked by hand

cg_thirdPersonRange 40, cg_thirdPersonAngle 0, FOCUS_DISTANCE 512. A
level view: 40 back and 8 up, pitched down by atan(8 / 552).

Looking 80 degrees down: the focus pitch stops at 45 ("don't go too
far overhead") while the camera swings by half the view's pitch, 40.

Looking 30 degrees up: the camera drops behind by 15.

A wall 20 behind the eye stops the 8 unit box 16 back, 0.4 of the way;
the camera rises 0.6 * 32 from there and is traced again.

In a tunnel the second trace stops under the ceiling (here 110 up: the
box's centre gets to 106, 6 / 22.4 of the way).

The view carries its collision to the camera.

## test an intermission camera has no bob or kick; Q1's sways idly

V_AddIdle at v_idlescale 1: pitch sin(t) * 0.3, yaw sin(2t) * 0.3, roll sin(t / 2) * 0.1.

## test a Q2 shot kicks the view back for the server frame it is fired in

The frame fired in is pushed 2 units back along the aim; the next one
is not.

The machinegun shakes and turns it at random instead.
