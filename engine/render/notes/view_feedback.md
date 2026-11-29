# view_feedback

How the view reacts to the body: damage flashes and kicks, liquid tints,
the item pickup flash, landing dips, weapon punch and the death view.

Q1 view.c: V_ParseDamage (cshift_damage, v_dmg_roll/pitch), V_SetContentsColor,
V_BonusFlash_f, V_CalcRefdef's dead roll. Q2 p_view.c: P_DamageFeedback
(damage_blend/alpha, kick angles), SV_CalcBlend, P_FallingDamage's fall kick,
the dead view. Q3 cg_view.c: CG_DamageFeedback / CG_DamageBlendBlob, the
landing change and CG_OffsetThirdPersonView's dead view. Each game also eases
the eye up a step instead of jumping it there (Q1 V_CalcRefdef's oldz, Q2
cl.predicted_step, Q3 cg.stepChange). `place` puts it together with the
game's sway (view_sway.jac) into where the eye and the gun are this frame.

## ScreenTint

One full-screen colour layer, composed in order as V_CalcBlend does.

## ViewFeedback.barred

Whether a status bar covers the bottom of the view (Quake's, when
its HUD is not the corner one).

## ViewFeedback.take_damage

Turn the hits the player took since the last frame into a flash and
a kick, and clear them.

Q2 P_DamageFeedback STAT_FLASHES: 1 after a hit to health, 2 after
armor took one, shown for a server frame.

v_kickroll / v_kickpitch 0.6, v_kicktime 0.5.

## ViewFeedback.recoil

The player fired a weapon kicking the view this way (Q2 kick_origin
and kick_angles; the others kick by the weapon punch alone).

## ViewFeedback.pickup

V_BonusFlash_f / Q2 bonus_alpha: a gold flash on picking something up.

## ViewFeedback.landing

Q2 fall_value (pitch, fading over 0.3 s) or Q3 landChange (a dip).

## ViewFeedback.tick

A physics tick begins: keep the step offset the frames until the next
tick blend from, let the step ease on and move the sway along with the
body. Steps are events of the simulation, so their easing runs on its
ticks and is drawn between them like the body it offsets.

## ViewFeedback.step

A step up the body just climbed, in units. Q2 CL_PredictMovement keeps
one of 8 to 20 units (63 < step < 160 in eighths) and lowers the view by it
over 100 ms. Q3 CG_StepEvent rounds it to an EV_STEP_4, 8, 12 or 16, adds
what is left of the last one (at most 32) and lowers the view over 200 ms.
Q1 needs no event: `climb` watches the eye itself.

## ViewFeedback.ride

A mover (a plat, door, train or rotator) carried the body `rise` units.
Q1's V_CalcRefdef eases that like a step too, so a lift faster than 80
units a second leaves the eye 12 behind for the whole ride and a step off
its top (forward held against the shaft wall steps up to 18 units onto
the landing before the lift arrives) then jumps the eye in one frame. The
eye rides the lift rigidly instead, keeping the 12 for the steps: `climb`
eases the body's height less all it has been carried, which moves between
ticks with the body. Q2 and Q3 ease step events alone, so the ride never
touches them.

## ViewFeedback.climb

Units the eye sits below the body's eye this frame while it catches up
with a step. Q1 V_CalcRefdef ("smooth out stair step ups"): on the ground
and rising, the view follows at 80 units a second but never more than 12
behind, so a stair or a platform's lip eases in; anything else puts it
straight back on the body (`z` is the body as drawn this frame). Q2 and
Q3 lower it by the last `step` as that fades, `share` of the way through
the last physics tick.

## ViewFeedback.duck

The eye height changed by `change` as the body crouched or stood. Q3
CG_OffsetFirstPersonView eases it over DUCK_TIME (100 ms) from where it
was; Q2's client lerps the view offset over the 100 ms server frame.

## ViewFeedback.duck_offset

Units below the body's eye that the crouch or stand being eased puts the
view, as the last tick left it (negative while crouching: the eye is still
above the lowered body eye).

## ViewFeedback.step_offset

Q2 and Q3: how far below the body the eye sits as the last tick left
it, the last step fading over 100 or 200 ms.

## ViewFeedback.status_flashes

STAT_FLASHES while the last hit's frame lasts.

## ViewFeedback.kick_share

How far the kick has come: Q1/Q2 fade it out over half a second; Q3
deflects for 100 ms and returns over 400 ms.

## ViewFeedback.pitch

Degrees to add to the view pitch (Quake's sense: positive looks down).

## ViewFeedback.eye_drop

Units the eye sinks: Q2 SV_CalcViewOffset lowers it by 0.4 of the
fall kick as that fades; Q3's landing dip deflects over 150 ms and
returns over 150 more.

## ViewFeedback.place

Where the eye and the gun are this frame. `body` is the body's eye as
drawn this frame (between ticks, engine/math/interpolation.jac), `share`
how far through the last tick that is, `clock` the simulation time shown
and `punch` the weapon punch in degrees (positive looks up). The eye is
eased up steps and dipped by landings, then the game's sway bobs and rolls
it and places the gun; the dead view replaces it all (Q3's stands off
from the body, kept out of `collision`'s walls), and an intermission
camera takes none of it (Q2 ClientEndServerFrame and Q3
CG_OffsetFirstPersonView skip it), Q1 swaying it gently instead
(V_CalcIntermissionRefdef's V_AddIdle at v_idlescale 1).

v_iroll_cycle 0.5 / level 0.1, v_ipitch 1 / 0.3, v_iyaw 2 / 0.3.

player_die levels the dead player's view angles.

## ViewFeedback.tints

The colour layers over the view, in V_CalcBlend order: the liquid the
eye is in, then damage, then the pickup flash.

## ViewFeedback.blob

CG_DamageBlendBlob: the blood sprite's offset (damageX, damageY in
units of 8 at 8 units ahead), its radius there and its opacity; empty
when not showing.

## killer_yaw

LookAtKiller: the yaw from a dead player toward whoever killed it, its own
when that was nobody else (Q2 killer_yaw, Q3 STAT_DEAD_YAW).

## death_view

The first-person dead view from `eye`, the body's eye where it lies (the
lying form of engine/world/demise.jac). Q1 V_CalcViewRoll rolls the player's
own view 80 degrees; Q2 SV_CalcViewOffset fixes it rolled 40 and looking 15
degrees up along killer_yaw.

## third_person_view

Q3 CG_OffsetThirdPersonView, which CG_CalcViewValues uses whenever the
player's health is gone (renderingThirdPerson). `eye` is the body's eye
(origin plus viewheight), `yaw` the way the view faces (STAT_DEAD_YAW for
the dead) and `pitch` its pitch in Quake's degrees, positive down. The view
aims at a point FOCUS_DISTANCE (512) ahead of the eye, along a pitch held to
45 degrees down; the camera rises 8 and backs off cg_thirdPersonRange (40)
along half the pitch (cg_thirdPersonAngle is 0). An 8 unit box traced from
the eye keeps it out of `collision`'s walls: stopped short, it rises by 32 of
what it lost and is traced again, for a tunnel's ceiling. Its pitch is then
the one that looks at the focus point.

CG_OffsetThirdPersonView traces with MASK_SOLID.
