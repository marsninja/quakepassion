# player_rig_tests

## SARGE_ROWS

Sarge's animation.cfg, legs rows already shifted past the torso frames.

## test lerp frames play each sequence at its own rate, loop its tail and hold the end

CG_ParseAnimationFile derives backward crouch and walk sequences.

LEGS_RUN's 11 frames at 21 fps: about 25 frame steps in 1.2 s, looping.

A non-looping sequence stops on its last frame.

A new sequence blends in from the frame on show rather than popping.

## test animation.cfg keywords set the head offset and fix the legs or torso

CG_PlayerAngles: fixed legs keep the torso's yaw with no lean; a fixed
torso takes none of the view's pitch.

## test legs run forwards, backpedal and turn toward the direction of travel

The legs lean into the run (CG_PlayerAngles: speed * 0.05 degrees).

Strafing left: the legs swing 45 degrees toward it, the torso a quarter.

Standing, a view turned past 40 degrees shuffles the feet.

## test jumps, landings and footsteps cue the character's sounds

PM_Footsteps: a running step every 320 ms.

500 units/s: delta 25, a short fall's landing thud.

## test the torso attacks per shot, stands when ready, and drops and raises on a switch

The attack holds its last frame until the weapon is ready again.

## test deaths pick one of three sequences and hold its dead pose

The last frame of the fall is held.

## test rigs join their parts through the tags and hold their weapon, barrel and flash

tag_torso lifts the torso 10, tag_head the head a further 20.

A shot shows the flash at tag_flash for a moment.

## test a respawning body leaves its corpse, which sinks and goes

BODY_QUEUE_SIZE keeps the eight newest.
