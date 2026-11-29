# player_rig

Q3 player bodies animated the way the original client animates them.

Legs and torso each run their own animation.cfg sequence (bg_pmove.c picks
them: PM_Footsteps, PM_CheckJump, PM_CrashLand, PM_Weapon, PM_TorsoAnimation;
cg_players.c CG_RunLerpFrame plays them), and the legs turn toward the
direction of travel while the torso and head follow the aim
(CG_PlayerAngles). `GatherModels` joins the parts through their tags every
frame; this module only decides what each part is doing.

## ANIM_BOTH_DEATH1

bg_public.h animNumber_t, as animation.cfg lists them, plus the two
reversed sequences CG_ParseAnimationFile derives.

## RIG_TIMER_LAND

bg_public.h TIMER_LAND and TIMER_GESTURE, in seconds.

## RIG_MOVE_OFFSETS

cg_players.c CG_PlayerAngles movementOffsets, by movementDir.

## rig_clips

animation.cfg rows as [first, count, loop, fps] (first already adjusted for
the legs, count negative for a reversed sequence) to the client's clips.

CG_ParseAnimationFile: crouched and walking backwards replay forwards.

## dress_rig

A body wearing its character's three part models.

Scramble small seeds so the first draws differ between bodies.

## hold_kit

Put a different weapon kit in the rig's hand.

## reset_rig

CG_ResetPlayerEntity and CG_ClearLerpFrame: a body that has just appeared
(spawned, respawned or teleported) stands facing its view.

## run_lerp_frame

cg_players.c CG_RunLerpFrame: advance one part through its sequence at the
sequence's own rate. A new sequence starts from the frame being shown, so
changes blend rather than pop.

Stuck at the end, it can change sequence at once.

## angle_delta

q_math.c AngleSubtract: the difference folded into [-180, 180).

## swing_angle

cg_players.c CG_SwingAngles: once the angle strays past its tolerance it
swings back toward `destination`, faster the further off it is, and never
lags by more than the clamp. Returns the new angle and whether it still
swings; `speed` is degrees per second.

## movement_dir

bg_pmove.c PM_SetMovementDir: eight directions of travel relative to the
view, from forward and right move signs.

Stop on the diagonal rather than crooked.

## PoseRig

Pose a rig for one step of its owner's play: bg_pmove.c's legs and torso
animation choices from movement and weapon use, cg_players.c's angles, and the
lerp frames. Sound cues (cg_event.c) are collected in `sounds` for the owner:
"jump", "land", "fall_medium", "fall_far", "step", "splash", "gasp",
"death1".."death3" and "pain25".."pain100".

## PoseRig.pose

Quake pitch is positive looking down.

g_combat.c player_die cycles the three deaths.

A gibbed body (EV_GIB_PLAYER) makes no death cry.

CG_PainEvent: at most two pain sounds a second, and a twitch.

CG_PlayerAnimation: shuffle the feet while the legs catch up.

## PoseRig.start_legs

PM_StartLegsAnim (blocked by a running legs timer unless forced).

## PoseRig.continue_legs

PM_ContinueLegsAnim.

## PoseRig.continue_torso

PM_ContinueTorsoAnim.

## PoseRig.animate_legs

PM_CheckJump, PM_GroundTraceMissed, PM_CrashLand and PM_Footsteps.

Leaving the ground upward is a jump (or a jump pad launch).

Walking off a ledge falls in the jump pose.

The bob cycle crosses a step every 128 of its 256 units.

## PoseRig.animate_torso

PM_Weapon and PM_TorsoAnimation: drop and raise on a switch, an attack
sequence per shot, standing again once the weapon is ready.

bg_pmove.c PM_Weapon's gesture adds EV_TAUNT.

EF_FIRING: the trigger is held while shots keep coming.

## PoseRig.spin_barrel

cg_weapons.c CG_MachinegunSpinAngle: barrels spin while firing and
coast to a stop over a second.

## PoseRig.turn_parts

cg_players.c CG_PlayerAngles: the head looks exactly along the view;
the legs point toward the direction of travel and the torso a quarter of
that, each swinging to catch up; the torso shows three quarters of the
pitch; the legs lean into their motion; a hit twitches the torso.

Anything but standing still keeps every part pointed the same way.

animation.cfg fixedtorso: the torso never pitches with the view.

animation.cfg fixedlegs: the legs follow the torso's yaw, upright.

Pull the angles back out of the hierarchical chain.

## rig_sound

The file a rig's sound cue plays (cg_players.c cg_customSoundNames from
the character's voice, cg_main.c footsteps by its footstep type).

## rig_sound_paths

Every file `rig_sound` can return for this rig.
