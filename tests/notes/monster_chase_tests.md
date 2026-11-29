# monster_chase_tests

Campaign monsters chasing through the real combat tick: steps blocked by
other bodies, stopping a step short of the enemy, Q2's pursuit of an enemy
out of sight, and the chase state in saves.

## chase_floor

A floor at z 0, as a point body stands on it (origin at its feet).

## test monsters block each other in a corridor and a corpse does not

Walls 40 units apart: too narrow to pass a 32 unit body in.

A guard standing in the way, 60 units ahead.

Their boxes are 16 units either side: the grunt never comes nearer
than 32, and it did close up to the guard.

Dead, the guard is a corpse (SOLID_NOT) and the grunt runs through.

## test a monster runs at the player and stops where its next step would reach them

Never inside the player's box (SV_movestep's trace).

knight_run1-8 step 16 20 13 7 16 20 14 6: within the longest of them,
and SV_CloseEnough's two units, of the player's box.

Running in place, it is not being carried anywhere.

## test a Q2 monster that loses its enemy makes for where it saw them, then along their trail

A wall hides everything beyond x 300 from the guard's side.

Seen at x 200, the player then goes through the gap and round the
corner, out of sight, leaving crumbs.

It keeps its enemy for as long as it takes (ai_run never gives up),
going through the gap and up the trail.

## test a Q2 monster with only a noise to go on stands its ground when it gets there

The player is out of reach of sight; the monster only heard something.

AI_SOUND_TARGET: within 64 units of the noise it stops and stands.

## test the chase survives a save

Part-way through a step that ends 12 units on and 20 degrees round.

The step goes on from where the body was drawn and ends where it did.

A monster that has never stepped writes nothing and loads untouched.

## charge_with

Begin the attack sequence `name` at `target`.

## charge_on

Play the attack a monster is in for `seconds`, in 20 Hz slices, carrying
each frame's step as the combat tick does.

## test a pain frame's step is a walkmove: whole, or not at all with a body in its way

mutant_move_pain2 throws it 24 back in its first frame.

A living soldier 10 units behind its box stops the step; nothing,
or a corpse, does not.

## test Q2 ai_charge walks along the monster's own facing, Q1's goes at the enemy

soldier_move_attack6: fourteen ai_charge distances, 168 by MODEL_SCALE
1.2. Facing north with its enemy due east, it runs north
(M_walkmove(self, self->s.angles[YAW], dist)).

hknight_char_a: ai_charge is ai_face and movetogoal. Facing its enemy
the hell knight runs at it, and takes no step that would reach its box
(SV_CloseEnough): it ends within its longest step of 25, and two
units, of the player's box, and never inside it.

Facing square away from its enemy it turns before it steps: nothing
for two frames (SV_StepDirection), though the frames step 20 and 25.

## test fliers take their attack frames' steps, backing off as they fire

flyer_frames_attack2: three frames, eight of -10 as it fires, six
more. Thirty-five units above its enemy's origin it keeps its height.

Level with its enemy it also rises 8 units with each step
(SV_movestep's FL_FLY branch) until it is 30 above.

hover_frames_start_attack, attack1 and end_attack: 1 1 1 -10 -10 0 1 1.

The Hornet creeps forward 1 a frame and is thrown back 20 on the
frame its rockets leave (boss2_frames_attack_rocket's ai_move).

ai_move with no distance is an M_walkmove all the same: a flier in
pain, level with its enemy, goes on rising 8 a frame toward its
height over them and does not otherwise move.

A walker in the air takes no step.

## test a monster in pain does not turn toward its enemy

The player stands square behind it and shoots it in the back.

Out of pain it comes round on them.

## test Q2's course correction is stopped by a body in the way as by a wall

Another soldier stands in the line to where the guard last saw its
enemy, a little to the right of it.

The box is stopped half-way down the line; 16 units to the left it
passes, so the guard makes for that side first (AI_PURSUE_TEMP) and
keeps the goal it put off.

A sweep that starts inside a body is not stopped by it; one that
meets it is, at the fraction where their boxes touch.

## test a knocked flier sheds its speed by SV_Physics_Step's friction

Level speed at sv_friction 6; rise at a third of it, on a control
speed never under sv_stopspeed 100.

## test a knocked or falling monster is stopped by other bodies

SV_FlyMove clips to entities: a soldier knocked at another 8 units
off stops against it, and at a corpse does not.

Knocked past it at an angle, it slides along the other's side.

One that falls on another comes to rest on its head, off the ground,
and falls on to the floor when the one below is gone.
